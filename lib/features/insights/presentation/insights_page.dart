import 'package:reception_workforce_scheduler/core/l10n/durations.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/insights/domain/fairness.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/shifts/data/shift_templates_repository.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/features/staffing/presentation/pages/staffing_requirements_page.dart'
    show localizedDayName;
import 'package:reception_workforce_scheduler/features/staffing/presentation/providers/staffing_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Every assignment of the last [weeks] weeks, including the current one.
final insightAssignmentsProvider = FutureProvider.autoDispose
    .family<List<ScheduleAssignment>, int>((ref, weeks) async {
  ref.watch(authEpochProvider);
  final repo = ref.watch(scheduleRepositoryProvider);
  final thisWeek = DateTimeUtils.getStartOfWeek(DateTime.now());
  final schedules = await Future.wait([
    for (var i = 0; i < weeks; i++)
      repo.getScheduleByWeek(
          DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7 * i)),
  ]);
  return [for (final s in schedules) ...?s?.assignments];
});

/// Weekend days (ISO weekday numbers), stored in `systemSettings/insights`.
final weekendDaysProvider = StreamProvider<Set<int>>((ref) {
  ref.watch(authEpochProvider);
  return ref
      .watch(firebaseFirestoreProvider)
      .collection('systemSettings')
      .doc('insights')
      .snapshots()
      .map((d) {
    final raw = d.data()?['weekendDays'];
    if (raw is! List) return {DateTime.friday};
    return {for (final v in raw) (v as num).toInt()};
  });
});

class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});

  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  int _weeks = 4;

  Future<void> _toggleWeekend(Set<int> current, int day, bool on) async {
    final next = {...current};
    on ? next.add(day) : next.remove(day);
    await ref
        .read(firebaseFirestoreProvider)
        .collection('systemSettings')
        .doc('insights')
        .set({'weekendDays': next.toList()..sort()});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final employees =
        ref.watch(employeesViewModelProvider).valueOrNull ?? const [];
    final weekend =
        ref.watch(weekendDaysProvider).valueOrNull ?? const {DateTime.friday};
    final async = ref.watch(insightAssignmentsProvider(_weeks));
    final staffing = ref.watch(staffingViewModelProvider);
    final requirements = resolveRequirements(staffing.requirements,
        ref.watch(shiftTemplatesProvider).valueOrNull ?? const []);
    final thisWeek = DateTimeUtils.getStartOfWeek(DateTime.now());
    final first = DateTime(
        thisWeek.year, thisWeek.month, thisWeek.day - 7 * (_weeks - 1));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => AppErrorView(
          error: e,
          stack: st,
          page: 'insights',
          onRetry: () => ref.invalidate(insightAssignmentsProvider(_weeks)),
        ),
        data: (assignments) {
          final loads = computeLoads(
            assignments: assignments,
            employees: employees,
            weekendDays: weekend,
            firstWeekStart: first,
          );
          final maxHours =
              loads.fold<double>(0, (m, p) => p.hours > m ? p.hours : m);
          return PageContainer(
            maxWidth: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final w in const [1, 4, 8])
                      ButtonSegment(value: w, label: Text(l10n.inWeeks(w))),
                  ],
                  selected: {_weeks},
                  onSelectionChanged: (s) => setState(() => _weeks = s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.inWeekend,
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final d in DateTimeUtils.daysOfWeek())
                      FilterChip(
                        label: Text(localizedDayName(l10n, d)),
                        selected: weekend.contains(d),
                        onSelected: (v) => _toggleWeekend(weekend, d, v),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (assignments.isEmpty)
                  EmptyState(icon: Icons.insights_outlined, title: l10n.inEmpty)
                else ...[
                  _scores(l10n, loads),
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.table_view_outlined),
                    label: Text(l10n.inCopy),
                    onPressed: () => _copy(loadsToTsv(loads, [
                      l10n.inName,
                      l10n.inHours,
                      l10n.inShifts,
                      l10n.inNights,
                      l10n.inWeekends,
                      l10n.inOvertime,
                    ])),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.list_alt_outlined),
                    label: Text(l10n.inCopyShifts),
                    onPressed: () => _copy(shiftsToTsv(
                      assignments: assignments,
                      employeeNames: {
                        for (final e in employees) e.id: e.fullName
                      },
                      areaNames: {
                        for (final a in staffing.areas) a.areaId: a.name
                      },
                      header: [
                        l10n.inDate,
                        l10n.inStart,
                        l10n.inEnd,
                        l10n.inArea,
                        l10n.inName,
                      ],
                    )),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final p in loads) _row(l10n, p, maxHours),
                  if (requirements.isNotEmpty)
                    _coverage(
                        l10n,
                        weeklyCoverage(
                          assignments: assignments,
                          requirements: requirements,
                          firstWeekStart: first,
                          weeks: _weeks,
                        )),
                ],
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _copy(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context)!.inCopied;
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(content: Text(copied)));
  }

  Widget _coverage(
      AppLocalizations l10n, List<({DateTime weekStart, int? percent})> weeks) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.inCoverage, style: theme.textTheme.titleMedium),
        Text(l10n.inCoverageHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        for (final w in weeks)
          if (w.percent != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      '${l10n.inWeekOf(DateFormat.MMMd(l10n.localeName).format(w.weekStart))}: ${w.percent}%'),
                  const SizedBox(height: AppSpacing.xs),
                  LinearProgressIndicator(
                      minHeight: 6, value: w.percent! / 100),
                ],
              ),
            ),
      ],
    );
  }

  Widget _scores(AppLocalizations l10n, List<PersonLoad> loads) {
    Widget pill(String label, int? score) {
      if (score == null) return const SizedBox.shrink();
      return StatusPill(
        label: l10n.inScore(label, score),
        tone: score >= 80
            ? Tone.success
            : score >= 60
                ? Tone.warning
                : Tone.danger,
        icon: score >= 80 ? Icons.balance : Icons.warning_amber_rounded,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          pill(l10n.inHours, fairnessScore(loads.map((p) => p.hours))),
          pill(l10n.inNights, fairnessScore(loads.map((p) => p.nights))),
          pill(l10n.inWeekends, fairnessScore(loads.map((p) => p.weekends))),
        ]),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.inScoreHint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _row(AppLocalizations l10n, PersonLoad p, double maxHours) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(p.name, style: theme.textTheme.titleSmall)),
              Text(formatHours(l10n, p.hours.round()),
                  style: theme.textTheme.titleMedium),
            ]),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: maxHours == 0 ? 0 : p.hours / maxHours,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text([
              '${l10n.inShifts}: ${p.shifts}',
              '${l10n.inNights}: ${p.nights}',
              '${l10n.inWeekends}: ${p.weekends}',
              if (p.overtimeHours > 0)
                '${l10n.inOvertime}: ${formatHours(l10n, p.overtimeHours.round())}',
            ].join(' · ')),
          ],
        ),
      ),
    );
  }
}
