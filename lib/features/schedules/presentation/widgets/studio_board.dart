import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/gap_finder.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/smart_builder.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/conflict_text.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

// ───────────────────────── drag payload & state ─────────────────────────

/// What is being dragged: a person from the tray, or a shift already on the
/// board.
class StudioPayload {
  final String? employeeId;
  final String? assignmentId;

  const StudioPayload.employee(String id)
      : employeeId = id,
        assignmentId = null;
  const StudioPayload.assignment(String id)
      : employeeId = null,
        assignmentId = id;

  bool get isAssignment => assignmentId != null;
}

/// The payload currently in flight (null when nothing is being dragged). Lets
/// every seat light up green/grey while a drag is in progress.
final studioDragProvider = StateProvider<StudioPayload?>((ref) => null);

String blockerText(AppLocalizations l10n, AssignBlocker b) => switch (b) {
      AssignBlocker.inactive => l10n.blkInactive,
      AssignBlocker.area => l10n.blkArea,
      AssignBlocker.overlap => l10n.blkOverlap,
      AssignBlocker.weeklyHours => l10n.blkWeeklyHours,
      AssignBlocker.availability => l10n.blkAvailability,
      AssignBlocker.leave => l10n.blkLeave,
      AssignBlocker.consecutiveDays => l10n.blkConsecutive,
    };

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String _minuteLabel(int m) =>
    '${((m % 1440) ~/ 60).toString().padLeft(2, '0')}:${((m % 1440) % 60).toString().padLeft(2, '0')}';

String _initial(String name) =>
    name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();

/// Runs [action] and offers Undo by restoring the shifts as they were.
Future<void> _withUndo(
  BuildContext context,
  ProviderContainer container,
  String message,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final long = MediaQuery.accessibleNavigationOf(context);
  final vm = container.read(schedulerViewModelProvider.notifier);
  final before = List<ScheduleAssignment>.from(
      container.read(schedulerViewModelProvider).schedule?.assignments ??
          const []);
  await action();
  messenger
    ..clearSnackBars()
    ..showTop(SnackBar(
      content: Text(message),
      duration: long ? const Duration(seconds: 30) : const Duration(seconds: 6),
      action: SnackBarAction(
        label: l10n.boardUndo,
        onPressed: () => vm.restoreAssignments(before),
      ),
    ));
}

// ───────────────────────── geometry of a seat block ─────────────────────────

/// One shift the day needs in one area (from the staffing rules), with the
/// shifts already placed in it.
class _Block {
  final ResolvedRequirement req;
  final DateTime start;
  final DateTime end;
  final List<ScheduleAssignment> filled;

  const _Block(this.req, this.start, this.end, this.filled);

  int get required => req.requiredCount;
}

class _AreaPlan {
  final ReceptionArea area;
  final List<_Block> blocks;
  final List<ScheduleAssignment> others;
  const _AreaPlan(this.area, this.blocks, this.others);
}

List<_AreaPlan> _planDay(SchedulerState state, DateTime day) {
  final dayStart = DateTime(day.year, day.month, day.day);
  final resolved =
      resolveRequirements(state.staffingRequirements, state.shiftTemplates)
          .where((r) => r.dayOfWeek == 0 || r.dayOfWeek == dayStart.weekday)
          .toList();
  final dayShifts = (state.schedule?.assignments ??
          const <ScheduleAssignment>[])
      .where((a) =>
          a.scheduledDate.year == day.year &&
          a.scheduledDate.month == day.month &&
          a.scheduledDate.day == day.day)
      .toList()
    ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));

  final areas = state.areas
      .where((a) => a.isActive || dayShifts.any((s) => s.areaId == a.areaId))
      .toList()
    ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

  final plans = <_AreaPlan>[];
  final claimed = <String>{};
  for (final area in areas) {
    final reqs = resolved.where((r) => r.areaId == area.areaId).toList()
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    final blocks = <_Block>[];
    for (final r in reqs) {
      final start = dayStart.add(Duration(minutes: r.startMinute));
      final end = r.isOvernightWindow
          ? dayStart.add(Duration(days: 1, minutes: r.endMinute))
          : dayStart.add(Duration(minutes: r.endMinute));
      final mine = dayShifts.where((a) {
        if (claimed.contains(a.id) || a.areaId != area.areaId) return false;
        if (a.shiftTemplateId != null &&
            a.shiftTemplateId == r.shiftTemplateId) {
          return true;
        }
        return a.startDateTime == start && a.endDateTime == end;
      }).toList();
      claimed.addAll(mine.map((a) => a.id));
      blocks.add(_Block(r, start, end, mine));
    }
    plans.add(_AreaPlan(area, blocks, const []));
  }
  // Shifts that match no staffing rule still belong on the board.
  return [
    for (final p in plans)
      _AreaPlan(
        p.area,
        p.blocks,
        dayShifts
            .where((a) => a.areaId == p.area.areaId && !claimed.contains(a.id))
            .toList(),
      ),
  ];
}

// ───────────────────────── the board ─────────────────────────

/// Drag-and-drop board for one day: every area shows its required shifts as
/// seats. Drop a person on a shift to assign, drop a shift on another shift to
/// move it, on another person to swap, on a day chip to move it to that day.
class StudioBoard extends ConsumerWidget {
  final DateTime day;
  final void Function(ScheduleAssignment) onOpenAssignment;
  final void Function(String areaId) onAddManual;

  const StudioBoard({
    super.key,
    required this.day,
    required this.onOpenAssignment,
    required this.onAddManual,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final plans = _planDay(state, day);
    final names = {for (final e in state.employees) e.id: e.fullName};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.swipe, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(l10n.studioIntro,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (plans.isEmpty)
          EmptyState(
            icon: Icons.room_outlined,
            title: l10n.boardSetupMissingTitle,
            message: l10n.boardSetupMissingBody,
          )
        else
          LayoutBuilder(builder: (context, c) {
            const gap = AppSpacing.md;
            final cols = c.maxWidth >= 860 ? 2 : 1;
            final width = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final p in plans)
                  SizedBox(
                    width: width,
                    child: _AreaPlanCard(
                      plan: p,
                      names: names,
                      onOpenAssignment: onOpenAssignment,
                      onAddManual: onAddManual,
                      day: day,
                    ),
                  ),
              ],
            );
          }),
      ],
    );
  }
}

class _AreaPlanCard extends StatelessWidget {
  final _AreaPlan plan;
  final Map<String, String> names;
  final DateTime day;
  final void Function(ScheduleAssignment) onOpenAssignment;
  final void Function(String areaId) onAddManual;

  const _AreaPlanCard({
    required this.plan,
    required this.names,
    required this.day,
    required this.onOpenAssignment,
    required this.onAddManual,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final required = plan.blocks.fold<int>(0, (s, b) => s + b.required);
    final filled = plan.blocks
        .fold<int>(0, (s, b) => s + b.filled.length.clamp(0, b.required));
    final complete = required > 0 && filled >= required;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child:
                      Text(plan.area.name, style: theme.textTheme.titleMedium),
                ),
                if (required > 0)
                  StatusPill(
                    label: l10n.studioSeatsOf(filled, required),
                    tone: complete ? Tone.success : Tone.warning,
                    icon: complete
                        ? Icons.check_circle_outline
                        : Icons.person_add_alt,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (plan.blocks.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(l10n.studioNoBlocks,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ),
            for (final b in plan.blocks) ...[
              _BlockView(
                block: b,
                area: plan.area,
                names: names,
                onOpenAssignment: onOpenAssignment,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (plan.others.isNotEmpty) ...[
              Text(l10n.studioOtherShifts, style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              for (final a in plan.others)
                _FilledSeat(
                  assignment: a,
                  name: names[a.employeeId] ?? '—',
                  onOpen: () => onOpenAssignment(a),
                ),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.boardAddPerson),
                onPressed: () => onAddManual(plan.area.areaId),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One required shift of an area: a drop target with N seats.
class _BlockView extends ConsumerWidget {
  final _Block block;
  final ReceptionArea area;
  final Map<String, String> names;
  final void Function(ScheduleAssignment) onOpenAssignment;

  const _BlockView({
    required this.block,
    required this.area,
    required this.names,
    required this.onOpenAssignment,
  });

  AssignBlocker? _blockerFor(
      SchedulerViewModel vm, SchedulerState state, StudioPayload p) {
    if (p.isAssignment) {
      final a = state.schedule?.assignments
          .where((x) => x.id == p.assignmentId)
          .firstOrNull;
      if (a == null) return AssignBlocker.inactive;
      return vm.blockerFor(a.employeeId, area.areaId, block.start, block.end,
          ignoreAssignmentIds: {a.id});
    }
    return vm.blockerFor(p.employeeId!, area.areaId, block.start, block.end);
  }

  bool _alreadyHere(SchedulerState state, StudioPayload p) {
    if (!p.isAssignment) return false;
    return block.filled.any((a) => a.id == p.assignmentId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final dragging = ref.watch(studioDragProvider);
    final container = ProviderScope.containerOf(context);

    // While something is being dragged, show whether it fits here.
    AssignBlocker? liveBlocker;
    var showLive = false;
    if (dragging != null && !_alreadyHere(state, dragging)) {
      showLive = true;
      liveBlocker = _blockerFor(vm, state, dragging);
    }

    final emptySeats = (block.required - block.filled.length).clamp(0, 99);

    return DragTarget<StudioPayload>(
      onWillAcceptWithDetails: (d) =>
          !_alreadyHere(state, d.data) &&
          _blockerFor(vm, state, d.data) == null,
      onAcceptWithDetails: (d) {
        final p = d.data;
        final messenger = ScaffoldMessenger.of(context);
        if (p.isAssignment) {
          final a = state.schedule!.assignments
              .firstWhere((x) => x.id == p.assignmentId);
          _withUndo(
              context,
              container,
              l10n.studioMoved(names[a.employeeId] ?? ''),
              () => vm.relocateAssignment(a.id,
                  areaId: area.areaId,
                  start: block.start,
                  end: block.end,
                  shiftTemplateId: block.req.shiftTemplateId));
        } else {
          final who = names[p.employeeId] ?? '';
          _withUndo(
              context,
              container,
              '${l10n.sbAssigned}: $who',
              () => vm.placeShift(
                  employeeId: p.employeeId!,
                  areaId: area.areaId,
                  start: block.start,
                  end: block.end,
                  shiftTemplateId: block.req.shiftTemplateId));
        }
        messenger.hideCurrentMaterialBanner();
      },
      builder: (context, candidate, rejected) {
        final hoverOk = candidate.isNotEmpty;
        final hoverNo = rejected.isNotEmpty;
        Color border = c.outlineVariant;
        Color bg = c.surface;
        if (showLive && liveBlocker == null) border = x.success;
        if (hoverOk) {
          border = x.success;
          bg = x.successContainer;
        }
        if (hoverNo) {
          border = c.error;
          bg = c.errorContainer;
        }

        String? hint;
        if (hoverOk) {
          final p = candidate.first!;
          final who = p.isAssignment
              ? names[state.schedule!.assignments
                      .firstWhere((a) => a.id == p.assignmentId)
                      .employeeId] ??
                  ''
              : names[p.employeeId] ?? '';
          hint = p.isAssignment
              ? l10n.studioDropMove(who)
              : l10n.studioDropAssign(who);
        } else if (hoverNo) {
          final b = _blockerFor(vm, state, rejected.first!);
          hint = b == null ? null : blockerText(l10n, b);
        }

        return AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: border,
              width: (hoverOk || hoverNo || (showLive && liveBlocker == null))
                  ? 2
                  : 1,
            ),
          ),
          child: Opacity(
            opacity: showLive && liveBlocker != null && !hoverNo ? 0.55 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, size: 16, color: c.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                        '${_minuteLabel(block.req.startMinute)}–${_minuteLabel(block.req.endMinute)}',
                        style: theme.textTheme.titleSmall),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(block.req.templateName,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: c.onSurfaceVariant)),
                    ),
                    if (showLive && !hoverOk && !hoverNo)
                      Icon(
                          liveBlocker == null
                              ? Icons.check_circle_outline
                              : Icons.block,
                          size: 18,
                          color: liveBlocker == null ? x.success : c.outline),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final a in block.filled)
                  _FilledSeat(
                    assignment: a,
                    name: names[a.employeeId] ?? '—',
                    onOpen: () => onOpenAssignment(a),
                  ),
                for (var i = 0; i < emptySeats; i++)
                  _EmptySeat(
                    onTap: () => showGapCandidates(
                      context,
                      ScheduleGap(
                        date: DateTime(block.start.year, block.start.month,
                            block.start.day),
                        areaId: area.areaId,
                        startMinute: block.req.startMinute,
                        endMinute: block.req.isOvernightWindow
                            ? block.req.endMinute + 1440
                            : block.req.endMinute,
                        missing: emptySeats,
                      ),
                      area.name,
                    ),
                  ),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Row(
                      children: [
                        Icon(hoverNo ? Icons.block : Icons.south,
                            size: 16, color: hoverNo ? c.error : x.success),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(hint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: hoverNo
                                      ? c.onErrorContainer
                                      : c.onSurface,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ───────────────────────── seats ─────────────────────────

/// A draggable source that picks the gesture by input: a quick drag with a
/// mouse, a long-press with a finger so the page can still scroll.
class _DragSource extends StatelessWidget {
  final StudioPayload data;
  final Widget child;
  final Widget feedback;

  const _DragSource(
      {required this.data, required this.child, required this.feedback});

  @override
  Widget build(BuildContext context) {
    final container = ProviderScope.containerOf(context);
    final fast = MediaQuery.sizeOf(context).width >= 900;
    void start() => container.read(studioDragProvider.notifier).state = data;
    void end() => container.read(studioDragProvider.notifier).state = null;
    final dim = Opacity(opacity: 0.35, child: child);

    if (fast) {
      return Draggable<StudioPayload>(
        data: data,
        feedback: feedback,
        childWhenDragging: dim,
        onDragStarted: start,
        onDragEnd: (_) => end(),
        child: child,
      );
    }
    return LongPressDraggable<StudioPayload>(
      data: data,
      feedback: feedback,
      childWhenDragging: dim,
      onDragStarted: start,
      onDragEnd: (_) => end(),
      child: child,
    );
  }
}

class _Feedback extends StatelessWidget {
  final String name;
  final String? sub;
  const _Feedback({required this.name, this.sub});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      color: theme.colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: theme.colorScheme.onPrimary,
              child: Text(_initial(name),
                  style: TextStyle(color: theme.colorScheme.primary)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: theme.colorScheme.onPrimary)),
                if (sub != null)
                  Text(sub!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onPrimary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A shift already on the board. Drag it to move; drop another shift on it to
/// swap the two people; tap for the menu.
class _FilledSeat extends ConsumerWidget {
  final ScheduleAssignment assignment;
  final String name;
  final VoidCallback onOpen;

  const _FilledSeat({
    required this.assignment,
    required this.name,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final container = ProviderScope.containerOf(context);
    final conflicts = state.conflictsByAssignment[assignment.id] ?? const [];
    final hasError = conflicts.any((k) => k.severity.name == 'error');
    final time =
        '${_hm(assignment.startDateTime)}–${_hm(assignment.endDateTime)}';

    final seat = InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onOpen,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 17,
              backgroundColor: c.primaryContainer,
              child: Text(_initial(name),
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: c.onPrimaryContainer)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Text(time,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: c.onSurfaceVariant)),
                ],
              ),
            ),
            if (conflicts.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Tooltip(
                  message: conflictText(l10n, conflicts.first),
                  child: Icon(
                      hasError ? Icons.error : Icons.warning_amber_rounded,
                      size: 20,
                      color: hasError ? c.error : x.warning),
                ),
              ),
            Icon(Icons.drag_indicator, color: c.onSurfaceVariant),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: DragTarget<StudioPayload>(
        onWillAcceptWithDetails: (d) {
          final p = d.data;
          if (!p.isAssignment || p.assignmentId == assignment.id) return false;
          return vm.swapBlocker(p.assignmentId!, assignment.id) == null;
        },
        onAcceptWithDetails: (d) {
          final other = state.schedule!.assignments
              .firstWhere((a) => a.id == d.data.assignmentId);
          final otherName = state.employees
                  .where((e) => e.id == other.employeeId)
                  .firstOrNull
                  ?.fullName ??
              '';
          _withUndo(context, container, l10n.studioSwapped(otherName, name),
              () => vm.swapAssignmentOwners(other.id, assignment.id));
        },
        builder: (context, candidate, rejected) {
          final ok = candidate.isNotEmpty;
          final no = rejected.isNotEmpty;
          String? why;
          if (no &&
              rejected.first!.isAssignment &&
              rejected.first!.assignmentId != assignment.id) {
            final b =
                vm.swapBlocker(rejected.first!.assignmentId!, assignment.id);
            if (b != null) why = blockerText(l10n, b);
          }
          return Container(
            decoration: BoxDecoration(
              color: ok
                  ? x.infoContainer
                  : (no && why != null
                      ? c.errorContainer
                      : c.surfaceContainerLow),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                  color: ok
                      ? x.info
                      : (no && why != null ? c.error : Colors.transparent),
                  width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DragSource(
                  data: StudioPayload.assignment(assignment.id),
                  feedback: _Feedback(name: name, sub: time),
                  child: seat,
                ),
                if (ok)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Text(l10n.studioDropSwap(name),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                if (why != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Text(why,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: c.onErrorContainer,
                            fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EmptySeat extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptySeat({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: CustomPaint(
        painter: _DashedRRect(color: c.outline, radius: AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.md),
                Icon(Icons.person_add_alt, color: c.onSurfaceVariant),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(l10n.studioSeatEmpty,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: c.onSurfaceVariant)),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedRRect({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
          RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRect old) =>
      old.color != color || old.radius != radius;
}

// ───────────────────────── tray ─────────────────────────

/// Pinned strip with every person, dragged onto the board. While a shift is
/// being dragged it turns into a "remove" zone.
class StudioTray extends ConsumerWidget {
  final DateTime day;
  const StudioTray({super.key, required this.day});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final state = ref.watch(schedulerViewModelProvider);
    final dragging = ref.watch(studioDragProvider);
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final container = ProviderScope.containerOf(context);

    final settingsLimit = state.settings?.maxWeeklyHours ?? 48;
    final people = state.employees.where((e) => e.isActive).toList();
    final dayShifts =
        (state.schedule?.assignments ?? const <ScheduleAssignment>[])
            .where((a) =>
                a.scheduledDate.year == day.year &&
                a.scheduledDate.month == day.month &&
                a.scheduledDate.day == day.day)
            .toList();

    bool onLeave(Employee e) => state.leaves.any((l) =>
        l.employeeId == e.id &&
        l.status == LeaveStatus.approved &&
        !DateTime(day.year, day.month, day.day).isBefore(DateTime(
            l.startDateTime.year,
            l.startDateTime.month,
            l.startDateTime.day)) &&
        !DateTime(day.year, day.month, day.day).isAfter(DateTime(
            l.endDateTime.year, l.endDateTime.month, l.endDateTime.day)));

    // Free people first, then the ones with the fewest hours so far.
    double hoursOf(Employee e) =>
        state.schedule?.getWeeklyHoursForEmployee(e.id) ?? 0;
    people.sort((a, b) {
      final fa =
          onLeave(a) || dayShifts.any((s) => s.employeeId == a.id) ? 1 : 0;
      final fb =
          onLeave(b) || dayShifts.any((s) => s.employeeId == b.id) ? 1 : 0;
      if (fa != fb) return fa.compareTo(fb);
      return hoursOf(a).compareTo(hoursOf(b));
    });

    Widget content;
    if (dragging != null && dragging.isAssignment) {
      content = DragTarget<StudioPayload>(
        onWillAcceptWithDetails: (d) => d.data.isAssignment,
        onAcceptWithDetails: (d) {
          final a = state.schedule!.assignments
              .firstWhere((x) => x.id == d.data.assignmentId);
          final who = state.employees
                  .where((e) => e.id == a.employeeId)
                  .firstOrNull
                  ?.fullName ??
              '';
          _withUndo(context, container, '${l10n.boardShiftDeleted}: $who',
              () => vm.deleteAssignment(a.id));
        },
        builder: (context, candidate, rejected) {
          final hot = candidate.isNotEmpty;
          return Container(
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hot ? c.errorContainer : c.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                  color: hot ? c.error : c.outline, width: hot ? 2 : 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline,
                    color: hot ? c.error : c.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Text(l10n.studioDropRemove,
                    style: theme.textTheme.titleSmall?.copyWith(
                        color: hot ? c.onErrorContainer : c.onSurface)),
              ],
            ),
          );
        },
      );
    } else {
      content = SizedBox(
        height: 84,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: people.length,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, i) {
            final e = people[i];
            final todays =
                dayShifts.where((s) => s.employeeId == e.id).toList();
            final leave = onLeave(e);
            final hours = hoursOf(e);
            final limit =
                e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settingsLimit;
            String status;
            if (leave) {
              status = l10n.studioOnLeave;
            } else if (todays.isNotEmpty) {
              status = l10n.studioWorkingAt(
                  '${_hm(todays.first.startDateTime)}–${_hm(todays.first.endDateTime)}');
            } else {
              status = l10n.studioFree;
            }
            return _TrayChip(
              employee: e,
              status: status,
              dim: leave,
              ratio: limit <= 0 ? 0 : (hours / limit).clamp(0.0, 1.0),
            );
          },
        ),
      );
    }

    return Material(
      color: c.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  dragging != null && dragging.isAssignment
                      ? l10n.studioDropRemove
                      : l10n.studioTrayTitle,
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: c.onSurfaceVariant)),
              const SizedBox(height: 4),
              content,
            ],
          ),
        ),
      ),
    );
  }
}

class _TrayChip extends StatelessWidget {
  final Employee employee;
  final String status;
  final bool dim;
  final double ratio;

  const _TrayChip({
    required this.employee,
    required this.status,
    required this.dim,
    required this.ratio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);
    final chip = Container(
      width: 156,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: c.primaryContainer,
                child: Text(_initial(employee.fullName),
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: c.onPrimaryContainer)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(employee.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: c.onSurfaceVariant)),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 5,
              color: ratio >= 0.95 ? x.warning : c.primary,
              backgroundColor: c.surfaceContainerHigh,
            ),
          ),
        ],
      ),
    );

    return _DragSource(
      data: StudioPayload.employee(employee.id),
      feedback: _Feedback(name: employee.fullName),
      child: Opacity(opacity: dim ? 0.55 : 1, child: chip),
    );
  }
}

// ───────────────────────── day chip drop ─────────────────────────

/// Wraps a day chip so a shift can be dropped on it to move it to that day
/// (same area, same time of day).
class StudioDayDropTarget extends ConsumerWidget {
  final DateTime day;
  final Widget child;

  const StudioDayDropTarget(
      {super.key, required this.day, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(schedulerViewModelProvider);
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final container = ProviderScope.containerOf(context);
    final c = Theme.of(context).colorScheme;
    final x = AppColors.of(context);

    ({DateTime start, DateTime end})? target(ScheduleAssignment a) {
      final start = DateTime(day.year, day.month, day.day, a.startDateTime.hour,
          a.startDateTime.minute);
      return (start: start, end: start.add(a.duration));
    }

    ScheduleAssignment? find(StudioPayload p) => state.schedule?.assignments
        .where((a) => a.id == p.assignmentId)
        .firstOrNull;

    bool sameDay(ScheduleAssignment a) =>
        a.scheduledDate.year == day.year &&
        a.scheduledDate.month == day.month &&
        a.scheduledDate.day == day.day;

    return DragTarget<StudioPayload>(
      onWillAcceptWithDetails: (d) {
        if (!d.data.isAssignment) return false;
        final a = find(d.data);
        if (a == null || sameDay(a)) return false;
        final t = target(a)!;
        return vm.blockerFor(a.employeeId, a.areaId, t.start, t.end,
                ignoreAssignmentIds: {a.id}) ==
            null;
      },
      onAcceptWithDetails: (d) {
        final a = find(d.data)!;
        final t = target(a)!;
        final who = state.employees
                .where((e) => e.id == a.employeeId)
                .firstOrNull
                ?.fullName ??
            '';
        _withUndo(
            context,
            container,
            l10n.studioMovedToDay(who, DateFormat('EEE d MMM').format(day)),
            () => vm.relocateAssignment(a.id,
                areaId: a.areaId,
                start: t.start,
                end: t.end,
                shiftTemplateId: a.shiftTemplateId));
      },
      builder: (context, candidate, rejected) {
        final ok = candidate.isNotEmpty;
        final no = rejected.isNotEmpty;
        if (!ok && !no) return child;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: ok ? x.success : c.error, width: 3),
          ),
          child: child,
        );
      },
    );
  }
}
