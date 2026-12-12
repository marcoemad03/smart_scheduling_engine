import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/studio_board.dart'
    show blockerText;
import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';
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
    final state = ref.watch(schedulerViewModelProvider);
    final assignments = state.schedule?.assignments ?? const [];

    // The manager and anyone placed by hand first, then the rest by name.
    final people = state.employees.where((e) => e.isActive).toList()
      ..sort((a, b) {
        if (a.autoSchedule != b.autoSchedule) return a.autoSchedule ? 1 : -1;
        return a.fullName.compareTo(b.fullName);
      });

    return SectionCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(builder: (context, box) {
          final nameWidth = box.maxWidth < 600 ? 110.0 : 170.0;
          const minCell = 104.0;
          final fits = (box.maxWidth - nameWidth) / 7 >= minCell;
          final cellWidth = fits ? (box.maxWidth - nameWidth) / 7 : minCell;
          final tableWidth = nameWidth + cellWidth * 7;

          Widget dayHeader(int i) => SizedBox(
                width: cellWidth,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () => onOpenDay(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Text(
                            DateFormat('EEEE', l10n.localeName).format(days[i]),
                            style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: _sameDay(days[i], DateTime.now())
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant)),
                        Text(DateFormat('d/M').format(days[i]),
                            style: theme.textTheme.titleSmall),
                      ],
                    ),
                  ),
                ),
              );

          final table = SizedBox(
            width: tableWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  SizedBox(
                    width: nameWidth,
                    child: Text(l10n.employee,
                        style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                  for (var i = 0; i < 7; i++) dayHeader(i),
                ]),
                const Divider(height: AppSpacing.md),
                for (final emp in people)
                  _PersonRow(
                    employee: emp,
                    days: days,
                    assignments: assignments
                        .where((a) => a.employeeId == emp.id)
                        .toList(),
                    nameWidth: nameWidth,
                    cellWidth: cellWidth,
                    onOpenAssignment: onOpenAssignment,
                    onAddShift: onAddShift,
                  ),
                const Divider(height: AppSpacing.lg),
                _CoverageFooter(
                    days: days, nameWidth: nameWidth, cellWidth: cellWidth),
              ],
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.wgHint,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.sm),
              if (fits)
                table
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: table,
                ),
            ],
          );
        }));
  }
}

/// What is being dragged: one shift.
class _Drag {
  final ScheduleAssignment assignment;
  const _Drag(this.assignment);
}

class _PersonRow extends StatelessWidget {
  final Employee employee;
  final List<DateTime> days;
  final List<ScheduleAssignment> assignments;
  final double nameWidth;
  final double cellWidth;
  final void Function(ScheduleAssignment) onOpenAssignment;
  final void Function(Employee, DateTime) onAddShift;

  const _PersonRow({
    required this.employee,
    required this.days,
    required this.assignments,
    required this.nameWidth,
    required this.cellWidth,
    required this.onOpenAssignment,
    required this.onAddShift,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final weekHours = assignments.fold<double>(0,
        (s, a) => s + a.endDateTime.difference(a.startDateTime).inMinutes / 60);
    return Container(
      decoration: BoxDecoration(
        border:
            Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: nameWidth,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                    end: AppSpacing.sm, top: 6, bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(employee.fullName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    Wrap(spacing: 4, children: [
                      Text(l10n.boardHours(_hours(weekHours)),
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                      if (!employee.autoSchedule)
                        Text('• ${l10n.wgManual}',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.tertiary,
                                fontWeight: FontWeight.w700)),
                    ]),
                  ],
                ),
              ),
            ),
            for (final d in days)
              SizedBox(
                width: cellWidth,
                child: _Cell(
                  employee: employee,
                  day: d,
                  shifts: assignments
                      .where((a) => _sameDay(a.scheduledDate, d))
                      .toList()
                    ..sort(
                        (a, b) => a.startDateTime.compareTo(b.startDateTime)),
                  onOpenAssignment: onOpenAssignment,
                  onAdd: () => onAddShift(employee, d),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One person on one day: their shifts, extra hours beyond the 7 base hours,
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
        ..showSnackBar(SnackBar(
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
      ..showSnackBar(SnackBar(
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
    final extra = dayHours - kBaseDailyHours;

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
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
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
                          if (extra > 0)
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
      for (final k in conflicts) k.message,
    ].join('\n');

    final chip = Material(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          child: Column(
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

    final feedback = Material(
      elevation: 6,
      color: Colors.transparent,
      child: SizedBox(width: 110, child: chip),
    );
    final touch = theme.platform == TargetPlatform.android ||
        theme.platform == TargetPlatform.iOS;
    final data = _Drag(a);
    final dragging = Opacity(opacity: 0.35, child: chip);
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 600),
      child: touch
          ? LongPressDraggable<_Drag>(
              data: data,
              delay: const Duration(milliseconds: 250),
              feedback: feedback,
              childWhenDragging: dragging,
              child: chip,
            )
          : Draggable<_Drag>(
              data: data,
              feedback: feedback,
              childWhenDragging: dragging,
              child: chip,
            ),
    );
  }
}

/// Filled / needed per place and day, under the table.
class _CoverageFooter extends ConsumerWidget {
  final List<DateTime> days;
  final double nameWidth;
  final double cellWidth;
  const _CoverageFooter(
      {required this.days, required this.nameWidth, required this.cellWidth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final week = state.weekCoverage;
    if (week == null || week.days.every((d) => !d.hasRequirements)) {
      return const SizedBox.shrink();
    }
    final areas = state.areas
        .where((a) =>
            week.days.any((d) => d.intervals.any((i) => i.areaId == a.areaId)))
        .toList();

    (int, int)? cellFor(String areaId, DateTime day) {
      final d = week.days.where((d) => _sameDay(d.date, day)).firstOrNull;
      final list = d?.intervals.where((i) => i.areaId == areaId).toList() ?? [];
      if (list.isEmpty) return null;
      return (
        list.fold(0, (s, i) => s + i.scheduledCount.clamp(0, i.requiredCount)),
        list.fold(0, (s, i) => s + i.requiredCount),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.wgCoverage, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        for (final area in areas)
          Row(children: [
            SizedBox(
              width: nameWidth,
              child: Text(area.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ),
            for (final d in days)
              SizedBox(
                width: cellWidth,
                child: Builder(builder: (_) {
                  final v = cellFor(area.areaId, d);
                  if (v == null) {
                    return Text('—',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: c.onSurfaceVariant));
                  }
                  final (have, need) = v;
                  final short = have < need;
                  return Container(
                    margin: const EdgeInsets.all(2),
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      color: short ? c.errorContainer : x.successContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      short ? '$have/$need  ▼${need - have}' : '$have/$need ✓',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: short ? c.onErrorContainer : c.onSurface),
                    ),
                  );
                }),
              ),
          ]),
      ],
    );
  }
}
