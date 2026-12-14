import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/employee_report.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/whatsapp_link.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/print_schedule.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Which people already had their chat opened for which version of their
/// shifts. Key: "<weekStart>|<employeeId>", value: the shifts' fingerprint at
/// that moment. Lives for the session; a changed fingerprint means the person
/// needs a new message.
final whatsappSentProvider =
    StateProvider<Map<String, String>>((ref) => const {});

String _sentKey(DateTime weekStart, String employeeId) =>
    '${weekStart.year}-${weekStart.month}-${weekStart.day}|$employeeId';

String _hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// The message one employee receives: their own shifts only.
String composeShiftMessage({
  required AppLocalizations l10n,
  required String localeCode,
  required EmployeeWeekReport report,
  required DateTime weekStart,
  required Map<String, String> areaNames,
  String note = '',
}) {
  final dayFmt = DateFormat('EEEE d/M', localeCode);
  final rangeFmt = DateFormat('d MMM', localeCode);
  final end = weekStart.add(const Duration(days: 6));

  final b = StringBuffer()
    ..writeln(l10n.waMsgGreeting(report.employee.firstName))
    ..writeln()
    ..writeln(l10n.waMsgIntro(rangeFmt.format(weekStart), rangeFmt.format(end)))
    ..writeln();
  for (final a in report.shifts) {
    final nextDay = a.endDateTime.day != a.startDateTime.day;
    final time =
        '*${_hhmm(a.startDateTime)} – ${_hhmm(a.endDateTime)}*${nextDay ? ' (${l10n.waMsgNextDay})' : ''}';
    b.writeln(l10n.waMsgLine(
        dayFmt.format(a.startDateTime), time, areaNames[a.areaId] ?? ''));
  }
  final hours = report.totalHours;
  b
    ..writeln()
    ..writeln(l10n.waMsgTotal(hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1)));
  if (note.trim().isNotEmpty) {
    b
      ..writeln()
      ..writeln(note.trim());
  }
  b
    ..writeln()
    ..write(l10n.waMsgClosing);
  return b.toString();
}

enum _PhoneState { ok, missing, invalid }

class _Target {
  final EmployeeWeekReport report;
  final String? number;
  final _PhoneState phone;
  const _Target(this.report, this.number, this.phone);
}

/// Opens one person's WhatsApp chat with their message ready. Returns true when
/// the link was opened. Records it so the sender screen can show progress.
Future<bool> openWhatsAppFor({
  required BuildContext context,
  required WidgetRef ref,
  required EmployeeWeekReport report,
  required DateTime weekStart,
  required Map<String, String> areaNames,
  String note = '',
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final code =
      ref.read(schedulerViewModelProvider).settings?.whatsappCountryCode ??
          '20';
  final number =
      normalizeWhatsAppNumber(report.employee.phone, countryCode: code);
  if (number == null) {
    messenger.showTop(SnackBar(
        content: Text(report.employee.phone.trim().isEmpty
            ? '${report.employee.fullName}: ${l10n.waNoPhone}'
            : '${report.employee.fullName}: ${l10n.waBadPhone}')));
    return false;
  }
  final text = composeShiftMessage(
    l10n: l10n,
    localeCode: Localizations.localeOf(context).languageCode,
    report: report,
    weekStart: weekStart,
    areaNames: areaNames,
    note: note,
  );
  final ok = await launchUrl(whatsAppUri(number, text),
      mode: LaunchMode.externalApplication);
  if (!ok) {
    messenger.showTop(SnackBar(content: Text(l10n.waCouldNotOpen)));
    return false;
  }
  final key = _sentKey(weekStart, report.employee.id);
  ref
      .read(whatsappSentProvider.notifier)
      .update((m) => {...m, key: report.fingerprint});
  return true;
}

/// Asked right after publishing. Employees already get the new schedule in
/// the app (and as a phone notification); this offers WhatsApp on top.
Future<void> askToShareAfterPublish(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.check_circle_outline),
      title: Text(l10n.waAfterPublishTitle),
      content: Text(l10n.waAfterPublishBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, 'later'),
            child: Text(l10n.waAfterPublishLater)),
        OutlinedButton.icon(
            icon: const Icon(Icons.groups_outlined),
            onPressed: () => Navigator.pop(ctx, 'group'),
            label: Text(l10n.waAfterPublishGroup)),
        FilledButton.icon(
            icon: const Icon(Icons.chat),
            onPressed: () => Navigator.pop(ctx, 'each'),
            label: Text(l10n.waAfterPublishYes)),
      ],
    ),
  );
  if (!context.mounted) return;
  switch (choice) {
    case 'each':
      await showWhatsAppSender(context);
    case 'group':
      await showScheduleImage(context, ref.read(schedulerViewModelProvider));
  }
}

/// The "send everyone their schedule" screen.
Future<void> showWhatsAppSender(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _WhatsAppSenderDialog(),
  );
}

class _WhatsAppSenderDialog extends ConsumerStatefulWidget {
  const _WhatsAppSenderDialog();

  @override
  ConsumerState<_WhatsAppSenderDialog> createState() =>
      _WhatsAppSenderDialogState();
}

class _WhatsAppSenderDialogState extends ConsumerState<_WhatsAppSenderDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final state = ref.watch(schedulerViewModelProvider);
    final sent = ref.watch(whatsappSentProvider);
    final code = state.settings?.whatsappCountryCode ?? '20';
    final areaNames = {for (final a in state.areas) a.areaId: a.name};
    final localeCode = Localizations.localeOf(context).languageCode;

    final reports = buildEmployeeReports(
      weekStart: state.weekStart,
      assignments: state.schedule?.assignments ?? const [],
      employees: state.employees,
    );
    final withShifts = reports.where((r) => r.hasShifts).toList();
    final idle = reports.length - withShifts.length;

    final targets = [
      for (final r in withShifts)
        () {
          final raw = r.employee.phone.trim();
          final n = raw.isEmpty
              ? null
              : normalizeWhatsAppNumber(raw, countryCode: code);
          return _Target(
              r,
              n,
              raw.isEmpty
                  ? _PhoneState.missing
                  : (n == null ? _PhoneState.invalid : _PhoneState.ok));
        }(),
    ];

    bool isDone(_Target t) =>
        sent[_sentKey(state.weekStart, t.report.employee.id)] ==
        t.report.fingerprint;
    final reachable = targets.where((t) => t.phone == _PhoneState.ok).toList();
    final doneCount = reachable.where(isDone).length;
    final nextTarget = reachable.where((t) => !isDone(t)).firstOrNull;

    Future<void> open(_Target t) => openWhatsAppFor(
          context: context,
          ref: ref,
          report: t.report,
          weekStart: state.weekStart,
          areaNames: areaNames,
          note: _note.text,
        );

    return Dialog(
      insetPadding: narrow
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: narrow ? const RoundedRectangleBorder() : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: 680, maxHeight: narrow ? double.infinity : 780),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xl, AppSpacing.lg, AppSpacing.sm, AppSpacing.sm),
              child: Row(
                children: [
                  Icon(Icons.chat, color: c.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                      child: Text(l10n.waTitle,
                          style: theme.textTheme.titleLarge)),
                  IconButton(
                    tooltip: l10n.cancel,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                children: [
                  Text(l10n.waIntro,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: c.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.groups_outlined),
                      label: Text(l10n.imMenu),
                      onPressed: () => showScheduleImage(context, state),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.imPrivateTitle, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _note,
                    maxLines: 2,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.waNoteLabel,
                      hintText: l10n.waNoteHint,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (reachable.isNotEmpty) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                              l10n.waProgress(doneCount, reachable.length),
                              style: theme.textTheme.titleSmall),
                        ),
                        if (nextTarget != null)
                          FilledButton.icon(
                            icon: const Icon(Icons.send),
                            label: Text(
                                '${l10n.waNext}: ${nextTarget.report.employee.firstName}'),
                            onPressed: () => open(nextTarget),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: doneCount / reachable.length,
                        backgroundColor: c.surfaceContainerHigh,
                      ),
                    ),
                    if (nextTarget == null) ...[
                      const SizedBox(height: AppSpacing.md),
                      InfoBanner(tone: Tone.success, message: l10n.waAllDone),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  for (final t in targets)
                    _TargetTile(
                      target: t,
                      done: isDone(t),
                      changed: !isDone(t) &&
                          sent.containsKey(
                              _sentKey(state.weekStart, t.report.employee.id)),
                      message: composeShiftMessage(
                        l10n: l10n,
                        localeCode: localeCode,
                        report: t.report,
                        weekStart: state.weekStart,
                        areaNames: areaNames,
                        note: _note.text,
                      ),
                      onOpen: () => open(t),
                    ),
                  if (idle > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: Text('${l10n.waNoShiftsNothing}: $idle',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: c.onSurfaceVariant)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetTile extends StatelessWidget {
  final _Target target;
  final bool done;
  final bool changed;
  final String message;
  final VoidCallback onOpen;

  const _TargetTile({
    required this.target,
    required this.done,
    required this.changed,
    required this.message,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final r = target.report;
    final canOpen = target.phone == _PhoneState.ok;

    Widget status;
    if (target.phone == _PhoneState.missing) {
      status = StatusPill(
          label: l10n.waNoPhone,
          tone: Tone.warning,
          icon: Icons.phone_disabled);
    } else if (target.phone == _PhoneState.invalid) {
      status = StatusPill(
          label: l10n.waBadPhone, tone: Tone.danger, icon: Icons.error_outline);
    } else if (changed) {
      status = StatusPill(
          label: l10n.waChanged, tone: Tone.warning, icon: Icons.update);
    } else if (done) {
      status = StatusPill(
          label: l10n.waSent,
          tone: Tone.success,
          icon: Icons.check_circle_outline);
    } else {
      status = const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: 2),
          leading: CircleAvatar(
            backgroundColor: c.primaryContainer,
            child: Text(r.employee.fullName.characters.first.toUpperCase(),
                style: TextStyle(color: c.onPrimaryContainer)),
          ),
          title: Text(r.employee.fullName, style: theme.textTheme.titleSmall),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Align(
                alignment: AlignmentDirectional.centerStart, child: status),
          ),
          trailing: FilledButton.tonal(
            onPressed: canOpen ? onOpen : null,
            child: Text(done ? l10n.waResend : l10n.waSend),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.waPreview,
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: SelectableText(message.replaceAll('*', ''),
                  style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}

/// Unpublishing hides the week from every employee, so it is never one tap.
Future<bool> confirmUnpublish(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.unpublished_outlined),
      title: Text(l10n.unpublishConfirmTitle),
      content: Text(l10n.unpublishConfirmBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.unpublish)),
      ],
    ),
  );
  return ok == true;
}
