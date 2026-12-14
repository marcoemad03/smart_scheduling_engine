import 'package:reception_workforce_scheduler/features/employees/data/employee_photos.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/studio_board.dart'
    show blockerText;
import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/conflict_text.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _hours(double h) =>
    h == h.roundToDouble() ? h.toStringAsFixed(0) : h.toStringAsFixed(1);

/// "8ص" / "3م" in Arabic, "8a" / "3p" otherwise; minutes only when set.
String _clock(DateTime d, bool ar) {
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute == 0 ? '' : ':${d.minute.toString().padLeft(2, '0')}';
  final suffix = d.hour < 12 ? (ar ? 'ص' : 'a') : (ar ? 'م' : 'p');
  return '$h12$mm$suffix';
}

/// The whole week at once: one row per person (names at the start, which is
/// the right side in Arabic), one column per day. Drag a shift onto another
/// cell to move it; drop it on a cell that already has a shift to swap them.
class WeekGrid extends ConsumerWidget {
  final List<DateTime> days;
  final void Function(ScheduleAssignment) onOpenAssignment;
  final void Function(Employee, DateTime) onAddShift;
  final void Function(int dayIndex) onOpenDay;

  const WeekGrid({
    super.key,
    required this.days,
    required this.onOpenAssignment,
    required this.onAddShift,
    required this.onOpenDay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final state = ref.watch(schedulerViewModelProvider);
    final assignments = state.schedule?.assignments ?? const [];
    final scale = MediaQuery.textScalerOf(context).scale(1);

    // The manager and anyone placed by hand first, then the rest by name.
    final people = state.employees.where((e) => e.isActive).toList()
      ..sort((a, b) {
        if (a.autoSchedule != b.autoSchedule) return a.autoSchedule ? 1 : -1;
        return a.fullName.compareTo(b.fullName);
      });

    List<ScheduleAssignment> shiftsOf(Employee e, DateTime d) => assignments
        .where((a) => a.employeeId == e.id && _sameDay(a.scheduledDate, d))
        .toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));

    // Row heights are worked out from the data so the pinned names column
    // and the scrolling days stay level.
    final baseHours = state.settings?.baseDailyHours ?? kBaseDailyHours;
    double rowHeight(Employee e) {
      var h = 60.0 * scale;
      for (final d in days) {
        final mine = shiftsOf(e, d);
        if (mine.isEmpty) continue;
        final hours = mine.fold<double>(
            0,
            (s, a) =>
                s + a.endDateTime.difference(a.startDateTime).inMinutes / 60);
        final need = 14 +
            mine.length * (kChipHeight * scale + 2) +
            (hours > baseHours + 0.01 ? 20 * scale : 0);
        if (need > h) h = need;
      }
      return h;
    }

    final headerH = 50.0 * scale;
    final footTitleH = 32.0 * scale;
    final footRowH = 28.0 * scale;
    final week = state.weekCoverage;
    final footAreas = week == null
        ? const <ReceptionArea>[]
        : state.areas
            .where((a) => week.days
                .any((d) => d.intervals.any((i) => i.areaId == a.areaId)))
            .toList();
    (int, int)? coverage(String areaId, DateTime day) {
      final d = week?.days.where((d) => _sameDay(d.date, day)).firstOrNull;
      final list = d?.intervals.where((i) => i.areaId == areaId).toList() ?? [];
      if (list.isEmpty) return null;
      return (
        list.fold(0, (s, i) => s + i.scheduledCount.clamp(0, i.requiredCount)),
        list.fold(0, (s, i) => s + i.requiredCount),
      );
    }

    BoxDecoration rowLine() => BoxDecoration(
        border: Border(bottom: BorderSide(color: c.outlineVariant)));

    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LayoutBuilder(builder: (context, box) {
        final nameWidth = box.maxWidth < 600 ? 104.0 : 170.0;
        const minCell = 100.0;
        final avail = box.maxWidth - nameWidth;
        final fits = avail / 7 >= minCell;
        final cellWidth = fits ? avail / 7 : minCell;
        final heights = [for (final e in people) rowHeight(e)];

        Widget dayHeader(int i) {
          final today = _sameDay(days[i], DateTime.now());
          return SizedBox(
            width: cellWidth,
            height: headerH,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap: () => onOpenDay(i),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: today
                    ? BoxDecoration(
                        color: c.primaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(AppRadius.sm))
                    : null,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(DateFormat('EEEE', l10n.localeName).format(days[i]),
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: today ? c.primary : c.onSurfaceVariant)),
                    Text(DateFormat('d MMM', l10n.localeName).format(days[i]),
                        maxLines: 1, style: theme.textTheme.labelSmall),
                  ],
                ),
              ),
            ),
          );
        }

        final names = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: headerH,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l10n.employee,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: c.onSurfaceVariant)),
              ),
            ),
            for (var i = 0; i < people.length; i++)
              Container(
                height: heights[i],
                decoration: rowLine(),
                child: _NameCell(
                    employee: people[i],
                    weekHours: assignments
                        .where((a) => a.employeeId == people[i].id)
                        .fold<double>(
                            0,
                            (s, a) =>
                                s +
                                a.endDateTime
                                        .difference(a.startDateTime)
                                        .inMinutes /
                                    60)),
              ),
            if (footAreas.isNotEmpty) ...[
              SizedBox(
                height: footTitleH,
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Text(l10n.wgCoverage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall),
                ),
              ),
              for (final area in footAreas)
                SizedBox(
                  height: footRowH,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(area.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          ],
        );

        final grid = SizedBox(
          width: cellWidth * 7,
          child: Column(
            children: [
              Row(children: [for (var i = 0; i < 7; i++) dayHeader(i)]),
              for (var i = 0; i < people.length; i++)
                Container(
                  height: heights[i],
                  decoration: rowLine(),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final d in days)
                        SizedBox(
                          width: cellWidth,
                          child: _Cell(
                            employee: people[i],
                            day: d,
                            shifts: shiftsOf(people[i], d),
                            onOpenAssignment: onOpenAssignment,
                            onAdd: () => onAddShift(people[i], d),
                          ),
                        ),
                    ],
                  ),
                ),
              if (footAreas.isNotEmpty) ...[
                SizedBox(height: footTitleH),
                for (final area in footAreas)
                  SizedBox(
                    height: footRowH,
                    child: Row(children: [
                      for (final d in days)
                        SizedBox(
                          width: cellWidth,
                          child: _CoverageCell(value: coverage(area.areaId, d)),
                        ),
                    ]),
                  ),
              ],
            ],
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fits ? l10n.wgHint : '${l10n.wgHint} ${l10n.wgScrollHint}',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: nameWidth, child: names),
                Expanded(child: fits ? grid : _DaysScroller(child: grid)),
              ],
            ),
          ],
        );
      }),
    );
  }
}

/// Fixed height of one shift chip (before text scaling), so every row's
/// height can be known up front.
const kChipHeight = 38.0;

/// The days part of the table when it is wider than the screen: scrolls
/// sideways under the pinned names, with a visible bar.
class _DaysScroller extends StatefulWidget {
  final Widget child;
  const _DaysScroller({required this.child});

  @override
  State<_DaysScroller> createState() => _DaysScrollerState();
}

class _DaysScrollerState extends State<_DaysScroller> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: widget.child,
        ),
      );
}

/// What is being dragged: one shift.
class _Drag {
  final ScheduleAssignment assignment;
  const _Drag(this.assignment);
}

/// A person's name and week total, pinned at the start of their row.
class _NameCell extends StatelessWidget {
  final Employee employee;
  final double weekHours;
  const _NameCell({required this.employee, required this.weekHours});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: Row(children: [
        EmployeeAvatar(
            employeeId: employee.id, name: employee.fullName, radius: 16),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(employee.fullName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            Text(
                employee.autoSchedule
                    ? l10n.boardHours(_hours(weekHours))
                    : '${l10n.boardHours(_hours(weekHours))} · ${l10n.wgManual}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                    color: employee.autoSchedule
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.tertiary)),
          ],
        )),
      ]),
    );
  }
}

/// One person on one day: their shifts, extra hours beyond the normal day (settings),
/// and a drop target.
class _Cell extends ConsumerWidget {
  final Employee employee;
  final DateTime day;
  final List<ScheduleAssignment> shifts;
  final void Function(ScheduleAssignment) onOpenAssignment;
  final VoidCallback onAdd;

  const _Cell({
    required this.employee,
    required this.day,
    required this.shifts,
    required this.onOpenAssignment,
    required this.onAdd,
  });

  /// Where the dragged shift would land in this cell: same clock times,
  /// this day.
  (DateTime, DateTime) _landing(ScheduleAssignment a) {
    final from = DateTime(
        a.scheduledDate.year, a.scheduledDate.month, a.scheduledDate.day);
    final to = DateTime(day.year, day.month, day.day);
    final shift = to.difference(from);
    return (a.startDateTime.add(shift), a.endDateTime.add(shift));
  }

  /// The shift in this cell the dragged one would swap with, if any.
  ScheduleAssignment? _swapWith(ScheduleAssignment a) {
    if (a.employeeId == employee.id) return null;
    final (s, e) = _landing(a);
    return shifts
            .where(
                (x) => x.startDateTime.isBefore(e) && x.endDateTime.isAfter(s))
            .firstOrNull ??
        (shifts.length == 1 ? shifts.first : null);
  }

  AssignBlocker? _blocker(SchedulerViewModel vm, ScheduleAssignment a) {
    final other = _swapWith(a);
    if (other != null) return vm.swapBlocker(a.id, other.id);
    final (s, e) = _landing(a);
    return vm
        .blockerFor(employee.id, a.areaId, s, e, ignoreAssignmentIds: {a.id});
  }

  Future<void> _drop(
      BuildContext context, WidgetRef ref, ScheduleAssignment a) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final other = _swapWith(a);
    final blocker = _blocker(vm, a);
    final before = [
      ...?ref.read(schedulerViewModelProvider).schedule?.assignments
    ];

    Future<void> apply() async {
      if (other != null) {
        await vm.swapAssignmentOwners(a.id, other.id);
      } else {
        final (s, e) = _landing(a);
        await vm.moveToEmployee(a.id,
            employeeId: employee.id, start: s, end: e);
      }
      HapticFeedback.selectionClick();
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(
          content: Text(other != null ? l10n.wgSwapped : l10n.wgMoved),
          action: SnackBarAction(
              label: l10n.boardUndo,
              onPressed: () => vm.restoreAssignments(before)),
        ));
    }

    if (blocker == null) {
      await apply();
      return;
    }
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(
        duration: const Duration(seconds: 8),
        content: Text(blockerText(l10n, blocker)),
        action: SnackBarAction(label: l10n.wgForce, onPressed: apply),
      ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final dayHours = shifts.fold<double>(0,
        (s, a) => s + a.endDateTime.difference(a.startDateTime).inMinutes / 60);
    // Extra hours count only above the normal working day from the settings
    // (F9): a regular 8-hour shift is not overtime.
    final base = ref.watch(schedulerViewModelProvider
            .select((s) => s.settings?.baseDailyHours)) ??
        kBaseDailyHours;
    final extra = dayHours - base;

    return DragTarget<_Drag>(
      onWillAcceptWithDetails: (d) =>
          !(d.data.assignment.employeeId == employee.id &&
              _sameDay(d.data.assignment.scheduledDate, day)),
      onAcceptWithDetails: (d) => _drop(context, ref, d.data.assignment),
      builder: (context, candidates, _) {
        final dragged = candidates.firstOrNull?.assignment;
        final blocked = dragged != null && _blocker(vm, dragged) != null;
        final Color? tint = dragged == null
            ? null
            : blocked
                ? c.errorContainer
                : c.primaryContainer;
        return AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 120),
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: tint ?? c.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: dragged == null
                ? null
                : Border.all(color: blocked ? c.error : c.primary, width: 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: shifts.isEmpty ? onAdd : null,
            child: SizedBox.expand(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: shifts.isEmpty
                    ? Center(
                        child: Icon(Icons.add,
                            size: 16,
                            color: c.onSurfaceVariant.withValues(alpha: 0.5)))
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final a in shifts)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: _ShiftChip(
                                assignment: a,
                                onTap: () => onOpenAssignment(a),
                              ),
                            ),
                          if (extra > 0.01)
                            Text(l10n.wgExtraHours(_hours(extra)),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                    color: c.tertiary,
                                    fontWeight: FontWeight.w800)),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ShiftChip extends ConsumerWidget {
  final ScheduleAssignment assignment;
  final VoidCallback onTap;
  const _ShiftChip({required this.assignment, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final a = assignment;
    final ar = l10n.localeName.startsWith('ar');
    final area =
        state.areas.where((x) => x.areaId == a.areaId).firstOrNull?.name ?? '';
    final template = state.shiftTemplates
        .where((t) => t.templateId == a.shiftTemplateId)
        .firstOrNull;
    final conflicts = state.conflictsByAssignment[a.id] ?? const [];
    final hasError = conflicts.any((k) => k.severity == ConflictSeverity.error);

    // Color by part of the day so mornings, evenings and nights read apart.
    final day = DateTime(
        a.startDateTime.year, a.startDateTime.month, a.startDateTime.day);
    final period = mainPeriodOf(a.startDateTime.difference(day).inMinutes,
        a.endDateTime.difference(a.startDateTime).inMinutes);
    final x = AppColors.of(context);
    final c = theme.colorScheme;
    final (bg, fg) = hasError
        ? (c.errorContainer, c.onErrorContainer)
        : switch (period) {
            WorkPeriod.morning => (c.primaryContainer, c.onPrimaryContainer),
            WorkPeriod.evening => (
                c.secondaryContainer,
                c.onSecondaryContainer
              ),
            WorkPeriod.night => (x.nightContainer, c.onSurface),
          };
    final time = '${_clock(a.startDateTime, ar)}–${_clock(a.endDateTime, ar)}';
    final tooltip = [
      area,
      if (template != null) template.name,
      time,
      for (final k in conflicts) conflictText(l10n, k),
    ].join('\n');

    final chip = Material(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(area,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: fg, fontWeight: FontWeight.w800)),
                ),
                if (hasError) Icon(Icons.error, size: 12, color: fg),
              ]),
              Text(time,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );

    final scaled = MediaQuery.textScalerOf(context).scale(kChipHeight);
    final sizedChip = SizedBox(height: scaled, child: chip);
    final feedback = Material(
      elevation: 6,
      color: Colors.transparent,
      child: SizedBox(width: 110, child: sizedChip),
    );
    final touch = theme.platform == TargetPlatform.android ||
        theme.platform == TargetPlatform.iOS;
    final data = _Drag(a);
    final dragging = Opacity(opacity: 0.35, child: sizedChip);
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 600),
      child: touch
          ? LongPressDraggable<_Drag>(
              data: data,
              delay: const Duration(milliseconds: 250),
              feedback: feedback,
              childWhenDragging: dragging,
              child: sizedChip,
            )
          : Draggable<_Drag>(
              data: data,
              feedback: feedback,
              childWhenDragging: dragging,
              child: sizedChip,
            ),
    );
  }
}

/// Filled / needed for one place on one day, under the table.
class _CoverageCell extends StatelessWidget {
  final (int, int)? value;
  const _CoverageCell({required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);
    final v = value;
    if (v == null) {
      return Center(
          child: Text('—',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: c.onSurfaceVariant)));
    }
    final (have, need) = v;
    final short = have < need;
    final fg = short ? c.onErrorContainer : c.onSurface;
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: short ? c.errorContainer : x.successContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(short ? Icons.remove_circle_outline : Icons.check,
              size: 13, color: fg),
          const SizedBox(width: 3),
          Text('$have/$need',
              style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: fg,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}
