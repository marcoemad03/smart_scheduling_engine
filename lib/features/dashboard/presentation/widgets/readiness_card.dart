import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/readiness.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Quiet checks on the rules and the team. Shows nothing when all is healthy.
class ReadinessCard extends StatelessWidget {
  final SchedulerState state;
  const ReadinessCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final issues = evaluateReadiness(
      areas: state.areas,
      templates: state.shiftTemplates,
      rules: state.staffingRequirements,
      employees: state.employees,
    );
    if (issues.isEmpty) return const SizedBox.shrink();

    String text(ReadinessIssue i) => switch (i.type) {
          ReadinessType.brokenRules => l10n.rdBroken(i.count),
          ReadinessType.areasWithoutRules => l10n.rdBare(i.count),
          ReadinessType.capacityShortfall => l10n.rdCapacity(i.count, i.other),
          ReadinessType.employeesWithoutPhone => l10n.rdNoPhone(i.count),
        };
    Tone tone(ReadinessIssue i) => switch (i.type) {
          ReadinessType.brokenRules => Tone.danger,
          ReadinessType.employeesWithoutPhone => Tone.info,
          _ => Tone.warning,
        };

    return SectionCard(
      title: l10n.rdTitle,
      icon: Icons.health_and_safety_outlined,
      child: Column(children: [
        for (final i in issues)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InfoBanner(
              tone: tone(i),
              message: text(i),
              actionLabel: l10n.rdFix,
              onAction: () => context.go(i.route),
            ),
          ),
      ]),
    );
  }
}

/// One slim line for the schedule builder: the most important setup problem
/// that would make the generated schedule worse than it should be.
class PreflightBanner extends StatelessWidget {
  final SchedulerState state;
  const PreflightBanner({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final issues = evaluateReadiness(
      areas: state.areas,
      templates: state.shiftTemplates,
      rules: state.staffingRequirements,
      employees: state.employees,
    ).where((i) => i.type != ReadinessType.employeesWithoutPhone).toList();
    if (issues.isEmpty) return const SizedBox.shrink();
    final i = issues.first;
    final text = switch (i.type) {
      ReadinessType.brokenRules => l10n.rdBroken(i.count),
      ReadinessType.areasWithoutRules => l10n.rdBare(i.count),
      ReadinessType.capacityShortfall => l10n.rdCapacity(i.count, i.other),
      ReadinessType.employeesWithoutPhone => '',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: InfoBanner(
        tone: i.type == ReadinessType.brokenRules ? Tone.danger : Tone.warning,
        message: l10n.pfSummary(text) +
            (issues.length > 1 ? ' ${l10n.pfMore(issues.length - 1)}' : ''),
        actionLabel: l10n.rdFix,
        onAction: () => context.go(i.route),
      ),
    );
  }
}
