import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/employee_report.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/whatsapp_sender.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// One card per employee for the week being edited: the name is the headline,
/// then totals and every shift. Each card can be copied or sent on WhatsApp.
class EmployeeReportsPage extends ConsumerStatefulWidget {
  const EmployeeReportsPage({super.key});

  @override
  ConsumerState<EmployeeReportsPage> createState() =>
      _EmployeeReportsPageState();
}

class _EmployeeReportsPageState extends ConsumerState<EmployeeReportsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final locale = Localizations.localeOf(context).languageCode;
    final fmt = DateFormat('d MMM', locale);
    final end = state.weekStart.add(const Duration(days: 6));
    final areaNames = {for (final a in state.areas) a.areaId: a.name};

    final all = buildEmployeeReports(
      weekStart: state.weekStart,
      assignments: state.schedule?.assignments ?? const [],
      employees: state.employees,
    );
    final q = _query.trim().toLowerCase();
    final reports = [
      for (final r in all)
        if (q.isEmpty || r.employee.fullName.toLowerCase().contains(q)) r
    ]..sort((a, b) {
        if (a.hasShifts != b.hasShifts) return a.hasShifts ? -1 : 1;
        return a.employee.fullName.compareTo(b.employee.fullName);
      });
    final anyShift = all.any((r) => r.hasShifts);
    final dayFmt = DateFormat('EEEE d MMM', locale);
    final byId = {for (final e in state.employees) e.id: e};
    final onDayOff = <String>{
      for (final a in state.schedule?.assignments ?? const [])
        if (byId[a.employeeId]?.isDayOff(a.scheduledDate) ?? false)
          '${byId[a.employeeId]!.fullName} — ${dayFmt.format(a.scheduledDate)}',
    }.toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/admin/schedules');
          }
        }),
        title: Text(l10n.reportTitle),
        actions: const [PageHelpButton(), SizedBox(width: AppSpacing.sm)],
      ),
      body: PageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                    l10n.reportWeek(
                        fmt.format(state.weekStart), fmt.format(end)),
                    style: theme.textTheme.titleMedium),
                FilledButton.icon(
                  icon: const Icon(Icons.chat),
                  label: Text(l10n.waTitle),
                  onPressed:
                      anyShift ? () => showWhatsAppSender(context) : null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.reportSearch,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (anyShift) ...[
              InfoBanner(
                tone: onDayOff.isEmpty ? Tone.success : Tone.warning,
                icon: Icons.event_busy_outlined,
                title: l10n.reportDayOffTitle,
                message: onDayOff.isEmpty
                    ? l10n.reportDayOffNone
                    : onDayOff.join('\n'),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (!anyShift)
              EmptyState(
                icon: Icons.assignment_ind_outlined,
                title: l10n.reportTitle,
                message: l10n.reportEmpty,
                actionLabel: l10n.weeklyScheduleTitle,
                onAction: () => context.go('/admin/schedules'),
              )
            else
              LayoutBuilder(builder: (context, c) {
                const gap = AppSpacing.md;
                final cols = c.maxWidth >= 860 ? 2 : 1;
                final w = (c.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final r in reports)
                      SizedBox(
                        width: w,
                        child: _ReportCard(
                          report: r,
                          weekStart: state.weekStart,
                          areaNames: areaNames,
                        ),
                      ),
                  ],
                );
              }),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

String _hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

class _ReportCard extends ConsumerWidget {
  final EmployeeWeekReport report;
  final DateTime weekStart;
  final Map<String, String> areaNames;

  const _ReportCard({
    required this.report,
    required this.weekStart,
    required this.areaNames,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final dayFmt = DateFormat('EEE d/M', locale);
    final e = report.employee;
    final hours = report.totalHours;
    final hoursText = hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1);

    String message() => composeShiftMessage(
          l10n: l10n,
          localeCode: locale,
          report: report,
          weekStart: weekStart,
          areaNames: areaNames,
        ).replaceAll('*', '');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: c.primaryContainer,
                  child: Text(e.fullName.characters.first.toUpperCase(),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: c.onPrimaryContainer)),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(e.fullName,
                      style: theme.textTheme.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ),
                StatusPill(
                  label: l10n.reportHours(hoursText),
                  tone: report.hasShifts ? Tone.info : Tone.neutral,
                  icon: Icons.schedule,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (report.hasShifts)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  _Stat(l10n.reportDaysN(report.daysWorked)),
                  if (report.nightShifts > 0)
                    _Stat(l10n.reportNightsN(report.nightShifts)),
                  if (report.weekendShifts > 0)
                    _Stat(l10n.reportWeekendN(report.weekendShifts)),
                ],
              ),
            const SizedBox(height: AppSpacing.sm),
            if (!report.hasShifts)
              Text(l10n.reportNoShifts,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: c.onSurfaceVariant))
            else
              for (final a in report.shifts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 86,
                        child: Text(dayFmt.format(a.startDateTime),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      Text('${_hhmm(a.startDateTime)}–${_hhmm(a.endDateTime)}',
                          style: theme.textTheme.bodyMedium),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(areaNames[a.areaId] ?? '',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: c.onSurfaceVariant)),
                      ),
                    ],
                  ),
                ),
            if (report.hasShifts) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy),
                    label: Text(l10n.reportCopy),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: message()));
                      messenger
                          .showTop(SnackBar(content: Text(l10n.reportCopied)));
                    },
                  ),
                  FilledButton.tonalIcon(
                    icon: const Icon(Icons.chat),
                    label: Text(l10n.reportSendWhatsApp),
                    onPressed: () => openWhatsAppFor(
                      context: context,
                      ref: ref,
                      report: report,
                      weekStart: weekStart,
                      areaNames: areaNames,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String text;
  const _Stat(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: theme.textTheme.labelMedium),
    );
  }
}
