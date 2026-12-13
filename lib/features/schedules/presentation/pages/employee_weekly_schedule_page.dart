import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/utils/directional_icons.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/responses/data/shift_responses.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/employee_schedule_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// The employee's OWN published week. The schedule itself is read-only; the
/// employee can confirm or decline each upcoming shift.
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
    final responses =
        ref.watch(myShiftResponsesProvider).valueOrNull ?? const {};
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
        error: (e, _) => ErrorState(
          message: l10n.errorPrefix('$e'),
          retryLabel: l10n.tryAgain,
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
                  response: _current(responses[a.id], a),
                  onConfirm: () => _answer(a, ShiftResponseStatus.confirmed),
                  onDecline: () => _decline(a),
                ),
            ]),
          );
        },
      ),
    );
  }

  /// An answer counts only while the shift still starts when it did.
  ShiftResponse? _current(ShiftResponse? r, ScheduleAssignment a) =>
      (r?.shiftStart?.isAtSameMomentAs(a.startDateTime) ?? false) ? r : null;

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

  Future<void> _decline(ScheduleAssignment a) async {
    final note = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeclineDialog(),
    );
    // null = cancelled; an empty string is a decline without a reason.
    if (note == null || !mounted) return;
    await _answer(a, ShiftResponseStatus.declined, note: note);
  }

  Future<void> _answer(ScheduleAssignment a, ShiftResponseStatus status,
      {String note = ''}) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final employeeId = ref.read(currentEmployeeIdProvider);
    try {
      await ref.read(shiftResponsesRepositoryProvider).respond(
            assignmentId: a.id,
            employeeId: employeeId,
            status: status,
            shiftStart: a.startDateTime,
            note: note,
          );
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.myAnswerSent)));
    } catch (_) {
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.myAnswerFailed)));
    }
  }
}

class _ShiftCard extends StatelessWidget {
  final ScheduleAssignment shift;
  final String area;
  final String shiftName;
  final ShiftResponse? response;
  final VoidCallback onConfirm;
  final VoidCallback onDecline;

  const _ShiftCard({
    required this.shift,
    required this.area,
    required this.shiftName,
    required this.response,
    required this.onConfirm,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final d = shift.duration;
    final length = d.inMinutes % 60 == 0
        ? '${d.inHours}h'
        : '${d.inHours}h ${d.inMinutes % 60}m';
    final upcoming = shift.endDateTime.isAfter(DateTime.now());
    final ok = response?.status == ShiftResponseStatus.confirmed;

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
            if (upcoming) ...[
              const SizedBox(height: AppSpacing.md),
              if (response == null)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(l10n.myConfirm),
                      onPressed: onConfirm,
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.close, size: 18),
                      label: Text(l10n.myDecline),
                      onPressed: onDecline,
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(ok ? Icons.check_circle : Icons.cancel,
                        size: 20, color: ok ? c.primary : c.error),
                    Text(ok ? l10n.myConfirmed : l10n.myDeclined,
                        style: theme.textTheme.titleSmall),
                    TextButton(
                      onPressed: ok ? onDecline : onConfirm,
                      child: Text(l10n.myChange),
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

/// Pops the (possibly empty) reason, or null when cancelled. Owns its
/// controller so it is disposed only after the dialog has left the screen.
class _DeclineDialog extends StatefulWidget {
  const _DeclineDialog();

  @override
  State<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<_DeclineDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.myDeclineTitle),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l10n.myDeclineBody),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _ctrl,
            maxLength: 140,
            decoration: InputDecoration(labelText: l10n.myDeclineReason),
          ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
            onPressed: () => Navigator.pop(context, _ctrl.text),
            child: Text(l10n.myDecline)),
      ],
    );
  }
}
