import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/conflict_text.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Runs a save / publish / unpublish of the open week. Any failure is logged
/// and explained in plain words; a save conflict offers "load the latest and
/// apply my edits". The editor is never left stuck: its edits stay in place.
/// Returns true when [action] completed.
Future<bool> runScheduleAction(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action, {
  required String operation,
}) async {
  try {
    await action();
    return true;
  } catch (e, st) {
    if (!context.mounted) return false;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final week = ref
        .read(schedulerViewModelProvider)
        .weekStart
        .toIso8601String()
        .substring(0, 10);
    await showOperationError(
      context,
      e,
      st,
      page: 'schedule',
      operation: operation,
      week: week,
      onReloadAndReapply: () async {
        final applied = await ref
            .read(schedulerViewModelProvider.notifier)
            .reloadAndReapply();
        messenger
            .showTop(SnackBar(content: Text(l10n.conflictReapplied(applied))));
      },
    );
    return false;
  }
}

/// Before publishing: when the week still has must-fix problems, list them
/// and ask for an explicit "publish anyway", or refuse when the settings
/// block publishing with problems. Returns true when publishing may go on.
Future<bool> confirmPublish(BuildContext context, WidgetRef ref) async {
  final state = ref.read(schedulerViewModelProvider);
  final problems = state.mustFix;
  if (problems.isEmpty) return true;
  final blocked = state.settings?.blockPublishWithErrors ?? false;
  final l10n = AppLocalizations.of(context)!;
  final shown = problems.take(5).toList();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded,
          color: Theme.of(ctx).colorScheme.error),
      title: Text(l10n.publishProblemsTitle(problems.length)),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final c in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• ${conflictText(l10n, c)}'),
                ),
              if (problems.length > shown.length)
                Text(l10n.publishProblemsMore(problems.length - shown.length)),
              const SizedBox(height: 12),
              Text(blocked
                  ? l10n.publishProblemsBlocked
                  : l10n.publishProblemsAsk),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.publishProblemsFix),
        ),
        if (!blocked)
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.publishAnyway),
          ),
      ],
    ),
  );
  return ok == true;
}
