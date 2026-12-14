import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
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
