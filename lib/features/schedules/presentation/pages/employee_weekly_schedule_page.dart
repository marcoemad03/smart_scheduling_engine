import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/l10n/durations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/utils/directional_icons.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/employee_schedule_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// The employee's OWN published week, read-only. A published shift counts as
/// accepted: nobody has to confirm it. Someone who cannot come asks for a
/// day off or a swap from here.
class EmployeeWeeklySchedulePage extends ConsumerStatefulWidget {
  const EmployeeWeeklySchedulePage({super.key, this.initialWeek});

  /// Any day of the week to open on; defaults to this week.
  final DateTime? initialWeek;

  @override
  ConsumerState<EmployeeWeeklySchedulePage> createState() =>
      _EmployeeWeeklySchedulePageState();
}

class _EmployeeWeeklySchedulePageState
    extends ConsumerState<EmployeeWeeklySchedulePage> {
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _weekStart =
        DateTimeUtils.getStartOfWeek(widget.initialWeek ?? DateTime.now());
  }

  void _changeWeek(int dir) {
    setState(() => _weekStart = _weekStart.add(Duration(days: 7 * dir)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final employeeId = ref.watch(currentEmployeeIdProvider);
    final weekAsync = ref.watch(myWeekProvider(_weekStart));
    final range =
        '${DateFormat.MMMd(l10n.localeName).format(_weekStart)} - ${DateFormat.yMMMd(l10n.localeName).format(_weekStart.add(const Duration(days: 6)))}';

    return Scaffold(
      appBar: AppBar(
        title: Text(range),
        actions: [
          const PageHelpButton(),
          IconButton(
            icon: Icon(DirectionalIcons.chevronBackward(context)),
            onPressed: () => _changeWeek(-1),
          ),
          IconButton(
            icon: Icon(DirectionalIcons.chevronForward(context)),
            onPressed: () => _changeWeek(1),
          ),
        ],
      ),
      body: weekAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => AppErrorView(
          error: e,
          stack: st,
          page: 'my-week',
          onRetry: () => ref.invalidate(myWeekProvider(_weekStart)),
        ),
        data: (week) {
          if (week.publishedSchedule == null) {
            return EmptyState(
                icon: Icons.event_busy_outlined,
                title: l10n.noPublishedWeekYet);
          }
          final from = _weekStart.subtract(const Duration(days: 1));
          final to = _weekStart.add(const Duration(days: 7));
          final shifts = week
              .myAssignments(employeeId)
              .where((a) =>
                  !a.startDateTime.isBefore(from) &&
                  a.startDateTime.isBefore(to))
              .toList()
            ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
          if (shifts.isEmpty) {
            return EmptyState(
                icon: Icons.beach_access_outlined, title: l10n.noShiftsWeek);
          }
          return PageContainer(
            maxWidth: 720,
            child: Column(children: [
              for (final a in shifts)
                _ShiftCard(
                  shift: a,
                  area: week.areaNames[a.areaId] ?? a.areaId,
                  shiftName: _shiftName(l10n, a, week),
                  onCantCome: () => _cantCome(a),
                ),
            ]),
          );
        },
      ),
    );
  }

  /// The template's name (never its internal id), else a time-of-day label.
  String _shiftName(
      AppLocalizations l10n, ScheduleAssignment a, MyWeekData week) {
    final name = week.templateNames[a.shiftTemplateId];
    if (name != null && name.isNotEmpty) return name;
    if (a.isOvernight) return l10n.nightShift;
    final startMin = a.startDateTime.hour * 60 + a.startDateTime.minute;
    if (startMin < 720) return l10n.morningShift;
    if (startMin < 1080) return l10n.eveningShift;
    return l10n.lateShift;
  }

  /// "I can't come": the simple paths are a day off or a swap, both of
  /// which go to the manager for approval.
  Future<void> _cantCome(ScheduleAssignment a) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(l10n.myCantComeBody,
                style: Theme.of(ctx).textTheme.bodyMedium),
          ),
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            leading: const Icon(Icons.beach_access_outlined),
            title: Text(l10n.myAskDayOff),
            onTap: () => Navigator.pop(ctx, '/employee/leaves'),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(l10n.myAskSwap),
            onTap: () => Navigator.pop(ctx, '/employee/swaps'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ]),
      ),
    );
    if (choice == null || !mounted) return;
    context.go(choice);
  }
}

class _ShiftCard extends StatelessWidget {
  final ScheduleAssignment shift;
  final String area;
  final String shiftName;
  final VoidCallback onCantCome;

  const _ShiftCard({
    required this.shift,
    required this.area,
    required this.shiftName,
    required this.onCantCome,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final length = formatDuration(l10n, shift.duration);
    final upcoming = shift.startDateTime.isAfter(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat.MMMEd(l10n.localeName).format(shift.scheduledDate),
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.xs),
            Text(
                '${DateTimeUtils.formatTime(shift.startDateTime)} → ${DateTimeUtils.formatTime(shift.endDateTime)}',
                textDirection: TextDirection.ltr,
                style: theme.textTheme.headlineSmall),
            Text('$area • $shiftName • $length',
                style: theme.textTheme.bodyMedium),
            if (upcoming)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  icon: const Icon(Icons.event_busy_outlined, size: 18),
                  label: Text(l10n.myCantCome),
                  onPressed: onCantCome,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
