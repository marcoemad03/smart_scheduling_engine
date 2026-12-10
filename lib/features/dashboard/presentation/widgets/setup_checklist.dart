import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

class _Step {
  final String title;
  final String hint;
  final bool done;
  final String route;
  const _Step(this.title, this.hint, this.done, this.route);
}

List<_Step> _stepsFor(AppLocalizations l10n, SchedulerState s) => [
      _Step(l10n.ckAreas, l10n.ckAreasHint, s.areas.isNotEmpty, '/admin/areas'),
      _Step(l10n.ckShifts, l10n.ckShiftsHint, s.shiftTemplates.isNotEmpty,
          '/admin/shifts'),
      _Step(l10n.ckStaffing, l10n.ckStaffingHint,
          s.staffingRequirements.isNotEmpty, '/admin/staffing'),
      _Step(l10n.ckEmployees, l10n.ckEmployeesHint, s.employees.isNotEmpty,
          '/admin/employees'),
      _Step(l10n.ckGenerate, l10n.ckGenerateHint,
          (s.schedule?.assignments.isNotEmpty ?? false), '/admin/schedules'),
      _Step(l10n.ckPublish, l10n.ckPublishHint,
          s.schedule?.status == ScheduleStatus.published, '/admin/schedules'),
    ];

/// True when every setup step is done (the checklist then disappears).
bool setupComplete(AppLocalizations l10n, SchedulerState s) =>
    _stepsFor(l10n, s).every((e) => e.done);

/// "Get started" card: the six steps from an empty system to a published
/// schedule, with live progress. Each step opens the page where it is done.
class SetupChecklist extends StatelessWidget {
  final SchedulerState state;
  const SetupChecklist({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final steps = _stepsFor(l10n, state);
    final doneCount = steps.where((s) => s.done).length;
    final nextIndex = steps.indexWhere((s) => !s.done);

    return SectionCard(
      title: l10n.checklistTitle,
      subtitle: l10n.checklistSubtitle,
      icon: Icons.flag_outlined,
      trailing: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (doneCount < 4)
            FilledButton.tonalIcon(
              icon: const Icon(Icons.auto_fix_high, size: 18),
              label: Text(l10n.suStart),
              onPressed: () => context.go('/admin/setup'),
            ),
          StatusPill(
            label: l10n.checklistProgress(doneCount, steps.length),
            tone: doneCount == steps.length ? Tone.success : Tone.info,
            icon: doneCount == steps.length
                ? Icons.check_circle_outline
                : Icons.timelapse,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: doneCount / steps.length,
              backgroundColor: theme.colorScheme.surfaceContainerHigh,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < steps.length; i++)
            _StepRow(
              index: i + 1,
              step: steps[i],
              isNext: i == nextIndex,
              openLabel: l10n.ckOpen,
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int index;
  final _Step step;
  final bool isNext;
  final String openLabel;
  const _StepRow({
    required this.index,
    required this.step,
    required this.isNext,
    required this.openLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);

    return Semantics(
      container: true,
      label: '$index. ${step.title}',
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isNext ? c.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            step.done
                ? Icon(Icons.check_circle, color: x.success)
                : CircleAvatar(
                    radius: 12,
                    backgroundColor:
                        isNext ? c.primary : c.surfaceContainerHigh,
                    child: Text('$index',
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: isNext ? c.onPrimary : c.onSurfaceVariant,
                            fontWeight: FontWeight.w700)),
                  ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: step.done ? TextDecoration.lineThrough : null,
                      color: step.done
                          ? c.onSurfaceVariant
                          : (isNext ? c.onPrimaryContainer : c.onSurface),
                    ),
                  ),
                  if (!step.done)
                    Text(step.hint,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: isNext
                                ? c.onPrimaryContainer
                                : c.onSurfaceVariant)),
                ],
              ),
            ),
            if (!step.done)
              isNext
                  ? FilledButton(
                      onPressed: () => context.go(step.route),
                      child: Text(openLabel))
                  : TextButton(
                      onPressed: () => context.go(step.route),
                      child: Text(openLabel)),
          ],
        ),
      ),
    );
  }
}

/// What needs the manager's attention right now, or a calm "all good".
class AttentionCard extends StatelessWidget {
  final int pendingLeaves;
  final int pendingSwaps;
  final int scheduleErrors;
  final int shortAreasToday;
  final int declinedShifts;

  const AttentionCard({
    super.key,
    required this.pendingLeaves,
    required this.pendingSwaps,
    required this.scheduleErrors,
    required this.shortAreasToday,
    this.declinedShifts = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = <Widget>[];

    Widget row(Tone tone, String text, String route) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: InfoBanner(
            tone: tone,
            message: text,
            actionLabel: l10n.attnReview,
            onAction: () => context.go(route),
          ),
        );

    if (pendingLeaves > 0) {
      items.add(row(
          Tone.info, l10n.attnPendingLeaves(pendingLeaves), '/admin/leaves'));
    }
    if (declinedShifts > 0) {
      items.add(row(
          Tone.warning, l10n.attnDeclined(declinedShifts), '/admin/responses'));
    }
    if (pendingSwaps > 0) {
      items.add(
          row(Tone.info, l10n.attnPendingSwaps(pendingSwaps), '/admin/swaps'));
    }
    if (scheduleErrors > 0) {
      items.add(row(Tone.danger, l10n.attnScheduleErrors(scheduleErrors),
          '/admin/schedules'));
    }
    if (shortAreasToday > 0) {
      items.add(row(Tone.warning, l10n.attnShortToday(shortAreasToday),
          '/admin/schedules'));
    }

    if (items.isEmpty) {
      return InfoBanner(
        tone: Tone.success,
        message: l10n.attnAllGood,
      );
    }
    return SectionCard(
      title: l10n.attnTitle,
      icon: Icons.notifications_active_outlined,
      child: Column(children: items),
    );
  }
}
