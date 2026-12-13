import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/assistant_engine.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/scheduling_assistant_commands.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/conflict_text.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';

class _ChatMessage {
  final bool fromAdmin;
  final String text;
  final AssistantProposal? proposal;

  const _ChatMessage(
      {required this.fromAdmin, required this.text, this.proposal});
}

class AiAssistantPage extends ConsumerStatefulWidget {
  const AiAssistantPage({Key? key}) : super(key: key);

  @override
  ConsumerState<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends ConsumerState<AiAssistantPage> {
  final _messages = <_ChatMessage>[];
  final _controller = TextEditingController();

  List<String> _suggestions(AppLocalizations l10n) => [
        l10n.suggestion1,
        l10n.suggestion2,
        l10n.suggestion3,
        l10n.suggestion4,
        l10n.suggestion5,
        l10n.suggestion6,
        l10n.suggestion7,
        l10n.suggestion8,
      ];

  void _reply(String text, [AssistantProposal? proposal]) =>
      setState(() => _messages
          .add(_ChatMessage(fromAdmin: false, text: text, proposal: proposal)));

  void _send(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(fromAdmin: true, text: text));
      _controller.clear();
    });

    final state = ref.read(schedulerViewModelProvider);
    if (state.schedule == null) {
      _reply(AppLocalizations.of(context)!.loadWeekFirst);
      return;
    }

    final result = const RuleBasedCommandInterpreter().interpret(
      request: text,
      employees: state.employees,
      areas: state.areas,
      weekStart: state.weekStart,
      today: DateTime.now(),
    );
    final ar = result.arabic;
    String say(String arText, String enText) => ar ? arText : enText;

    if (result.question != null) {
      _reply(_answer(result.question!, state, ar));
      return;
    }
    if (result.commands.isEmpty) {
      _reply(result.notes.join('\n'));
      return;
    }

    final engine = AssistantEngine(
      settings: state.settings ?? _defaultSettings(),
      employees: state.employees,
      areas: state.areas,
      requirements: state.staffingRequirements,
      shiftTemplates: state.shiftTemplates,
      availabilities: state.availabilities,
      leaves: state.leaves,
      baseSchedule: state.schedule!,
      currentUserId:
          ref.read(schedulerViewModelProvider.notifier).currentUserId,
    );

    final proposal = engine.execute(result.commands, arabic: ar);
    final errors = proposal.conflicts
            .where((c) => c.severity == ConflictSeverity.error)
            .length +
        proposal.staffingConflicts.length;
    final changed = proposal.added.length +
        proposal.removed.length +
        proposal.modified.length;
    final buffer = StringBuffer()
      ..writeln(say('هعمل كده:', 'Here is the plan:'));
    for (final c in result.commands) {
      buffer.writeln('• ${c.describe(arabic: ar)}');
    }
    buffer.writeln();
    for (final e in proposal.explanations) {
      buffer.writeln(e);
    }
    if (changed == 0) {
      _reply(buffer.toString().trim());
      return;
    }
    final pct = proposal.coverage.coveragePercentage.toStringAsFixed(0);
    buffer
      ..writeln()
      ..writeln(say(
          '+${proposal.added.length} وردية، −${proposal.removed.length}، '
              'متعدّل ${proposal.modified.length} • التغطية $pct%',
          '+${proposal.added.length} shifts, −${proposal.removed.length}, '
              '${proposal.modified.length} changed • coverage $pct%'))
      ..writeln(errors == 0
          ? say('مفيش مشاكل تمنع. اضغط «معاينة» وبعدين وافق.',
              'Nothing blocking. Tap Preview, then approve.')
          : say('فيه $errors مشكلة لازم تبص عليها في المعاينة قبل ما توافق.',
              '$errors issue(s) to check in the preview before approving.'));
    _reply(buffer.toString().trim(), proposal);
  }

  /// Answers a question about the open week without changing anything.
  String _answer(AssistantQuestion q, SchedulerState state, bool ar) {
    String say(String arText, String enText) => ar ? arText : enText;
    final names = {for (final e in state.employees) e.id: e.fullName};
    final areaNames = {for (final a in state.areas) a.areaId: a.name};
    final shifts = state.schedule?.assignments ?? const <ScheduleAssignment>[];
    String time(DateTime d) => DateTimeUtils.formatTime(d);

    switch (q) {
      case WhoWorksQuestion(:final date):
        final list = shifts
            .where((a) => DateUtils.isSameDay(a.scheduledDate, date))
            .toList()
          ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
        final day = dayLabel(date, ar);
        if (list.isEmpty) {
          return say('مفيش حد متسجل يوم $day.', 'Nobody is scheduled on $day.');
        }
        return [
          say('يوم $day شغال ${list.length}:', '${list.length} on $day:'),
          for (final a in list)
            '• ${names[a.employeeId] ?? '?'} — ${areaNames[a.areaId] ?? a.areaId} '
                '${time(a.startDateTime)}–${time(a.endDateTime)}',
        ].join('\n');

      case HoursQuestion(:final employeeId):
        final hours = <String, double>{};
        for (final a in shifts) {
          hours[a.employeeId] =
              (hours[a.employeeId] ?? 0) + a.duration.inMinutes / 60;
        }
        String h(double v) => v == v.roundToDouble()
            ? v.toStringAsFixed(0)
            : v.toStringAsFixed(1);
        if (employeeId != null) {
          final e = state.employees.firstWhere((e) => e.id == employeeId);
          final v = hours[employeeId] ?? 0;
          return say(
              '${e.fullName} شغال ${h(v)} ساعة الأسبوع ده (الحد الأقصى ${h(e.maxWeeklyHours)}).',
              '${e.fullName} works ${h(v)} h this week (max ${h(e.maxWeeklyHours)}).');
        }
        final rows = state.employees.toList()
          ..sort((a, b) => (hours[b.id] ?? 0).compareTo(hours[a.id] ?? 0));
        return [
          say('ساعات الأسبوع:', 'Hours this week:'),
          for (final e in rows)
            '• ${e.fullName}: ${h(hours[e.id] ?? 0)}'
                '${(hours[e.id] ?? 0) > e.maxWeeklyHours ? say(' ⚠ فوق الحد', ' ⚠ over max') : ''}',
        ].join('\n');

      case GapsQuestion():
        final cov = state.weekCoverage;
        final lines = <String>[];
        for (final d in cov?.days ?? const <DayCoverageResult>[]) {
          for (final i in d.intervals) {
            if (i.missingCount <= 0) continue;
            lines.add(say(
                '• ${dayLabel(d.date, true)}: ناقص ${i.missingCount} في ${areaNames[i.areaId] ?? i.areaId} ${clock(i.startMinute)}–${clock(i.endMinute)}',
                '• ${dayLabel(d.date, false)}: ${i.missingCount} short in ${areaNames[i.areaId] ?? i.areaId} ${clock(i.startMinute)}–${clock(i.endMinute)}'));
          }
        }
        if (cov == null || !cov.days.any((d) => d.hasRequirements)) {
          return say('مفيش احتياج متسجل للأسبوع ده، فمش هقدر أحسب النقص.',
              'No staffing needs are set for this week, so there is nothing to compare.');
        }
        if (lines.isEmpty) {
          return say('مفيش نقص. الأسبوع متغطي 100%.',
              'No gaps. The week is fully covered.');
        }
        return [
          say('فيه نقص في ${lines.length} مكان:', '${lines.length} gap(s):'),
          ...lines,
          say('قول «املا النواقص» وأنا أكمّلها.',
              'Say "Fill the gaps" and I will fill them.'),
        ].join('\n');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiAssistantTitle),
        actions: const [PageHelpButton(), SizedBox(width: 8)],
      ),
      body: Column(children: [
        Expanded(
          child: _messages.isEmpty
              ? _emptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _messages.length,
                  itemBuilder: (context, i) {
                    final m = _messages[i];
                    return Align(
                      alignment: m.fromAdmin
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 560),
                        decoration: BoxDecoration(
                          color: m.fromAdmin
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.text),
                            if (m.proposal != null) ...[
                              const SizedBox(height: 8),
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                FilledButton.icon(
                                  icon: const Icon(Icons.preview, size: 16),
                                  label: Text(l10n.preview),
                                  onPressed: () =>
                                      _showPreview(context, m.proposal!),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () => setState(() => _messages.add(
                                      _ChatMessage(
                                          fromAdmin: false,
                                          text: l10n.discardedMsg))),
                                  child: Text(l10n.discard),
                                ),
                              ]),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Wrap(
          spacing: 6,
          children: _suggestions(l10n)
              .map((s) => ActionChip(
                    label: Text(s, style: const TextStyle(fontSize: 11)),
                    onPressed: () => _send(s),
                  ))
              .toList(),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(hintText: l10n.assistantHint),
                onSubmitted: _send,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: () => _send(_controller.text),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.smart_toy_outlined, size: 64),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.assistantEmptyState,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Future<void> _showPreview(
      BuildContext context, AssistantProposal proposal) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Icon(
            proposal.isFullyValid ? Icons.verified : Icons.warning_amber,
            color: proposal.isFullyValid ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.proposedChanges)),
        ]),
        content: SizedBox(
          width: 520,
          height: 420,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(l10n.coverageAfterChange),
                Text(
                  '${proposal.coverage.totalScheduled}/${proposal.coverage.totalRequired} • '
                  '${proposal.coverage.coveragePercentage.toStringAsFixed(1)}% • '
                  '${proposal.isFullyValid ? l10n.valid : l10n.needsReview}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Divider(),
                _sectionTitle(l10n.addedCount('${proposal.added.length}')),
                ...proposal.added.map(_assignmentLine),
                _sectionTitle(l10n.removedCount('${proposal.removed.length}')),
                ...proposal.removed.map(_assignmentLine),
                _sectionTitle(
                    l10n.modifiedCount('${proposal.modified.length}')),
                ...proposal.modified.map((pair) => _assignmentLine(pair.$2)),
                const Divider(),
                _sectionTitle(l10n.validationFindings),
                if (proposal.conflicts.isEmpty &&
                    proposal.staffingConflicts.isEmpty)
                  Text(l10n.noConflicts),
                ...proposal.conflicts
                    .where((c) => c.severity == ConflictSeverity.error)
                    .map((c) => _bullet(conflictText(l10n, c))),
                ...proposal.staffingConflicts
                    .map((c) => _bullet(conflictText(l10n, c))),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton.icon(
            icon: const Icon(Icons.check),
            label: Text(l10n.approveApplyDraft),
            onPressed: () {
              ref
                  .read(schedulerViewModelProvider.notifier)
                  .adoptProposedAssignments(proposal.proposedDraft.assignments);
              Navigator.pop(ctx);
              setState(() => _messages.add(
                  _ChatMessage(fromAdmin: false, text: l10n.appliedToDraft)));
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 4),
        child: Text(t,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      );

  Widget _assignmentLine(ScheduleAssignment a) {
    final state = ref.read(schedulerViewModelProvider);
    final name = state.employees
            .where((e) => e.id == a.employeeId)
            .map((e) => e.fullName)
            .firstOrNull ??
        '?';
    final area = state.areas
            .where((x) => x.areaId == a.areaId)
            .map((x) => x.name)
            .firstOrNull ??
        a.areaId;
    final locale = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        '• $name — $area • ${DateFormat('EEE d/M', locale).format(a.scheduledDate)} '
        '${DateTimeUtils.formatTime(a.startDateTime)}–${DateTimeUtils.formatTime(a.endDateTime)}',
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('• '),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ]),
      );
}

SystemSettings _defaultSettings() {
  return SystemSettings.defaults();
}
