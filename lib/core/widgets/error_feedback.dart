import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/core/error_reporter.dart';
import 'package:reception_workforce_scheduler/core/errors/app_error.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// The one message a person sees for an error of [kind].
String errorKindMessage(AppLocalizations l10n, AppErrorKind kind) =>
    switch (kind) {
      AppErrorKind.offline => l10n.errOffline,
      AppErrorKind.permission => l10n.errPermission,
      AppErrorKind.conflict => l10n.errConflict,
      AppErrorKind.notFound => l10n.errNotFound,
      AppErrorKind.unknown => l10n.errUnknown,
    };

/// Localized, non-technical text for [error]. Never the raw exception.
String friendlyError(AppLocalizations l10n, Object error) =>
    errorKindMessage(l10n, classifyError(error));

/// Writes [error] to the errors log with where it happened.
void logUserError(
  Object error,
  StackTrace? stack, {
  required String page,
  required String operation,
  String? week,
}) {
  ErrorReporter.instance?.reportOperation(
    page: page,
    operation: operation,
    week: week,
    kind: classifyError(error).name,
    details: describeForLog(error),
    stack: stack,
  );
}

/// Logs [error] and tells the person what went wrong in plain words.
///
/// A save conflict with [onReloadAndReapply] opens a small dialog that offers
/// to load the latest version and apply this person's edits on top of it.
Future<void> showOperationError(
  BuildContext context,
  Object error,
  StackTrace? stack, {
  required String page,
  required String operation,
  String? week,
  Future<void> Function()? onReloadAndReapply,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final errorColor = Theme.of(context).colorScheme.error;
  final kind = classifyError(error);
  logUserError(error, stack, page: page, operation: operation, week: week);

  if (kind == AppErrorKind.conflict && onReloadAndReapply != null) {
    final reload = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.sync_problem_outlined),
        title: Text(l10n.conflictTitle),
        content: Text(l10n.conflictBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.notNow)),
          FilledButton.icon(
              icon: const Icon(Icons.sync),
              onPressed: () => Navigator.pop(ctx, true),
              label: Text(l10n.conflictReload)),
        ],
      ),
    );
    if (reload != true) return;
    try {
      await onReloadAndReapply();
    } catch (e, st) {
      logUserError(e, st, page: page, operation: 'reload', week: week);
      messenger.showTop(SnackBar(
          content: Text(friendlyError(l10n, e)), backgroundColor: errorColor));
    }
    return;
  }

  messenger.showTop(SnackBar(
    content: Text(errorKindMessage(l10n, kind)),
    backgroundColor: errorColor,
  ));
}

/// Failed-to-load view: a plain message and a retry. Logs the error once.
class AppErrorView extends StatefulWidget {
  final Object error;
  final StackTrace? stack;
  final String page;
  final VoidCallback? onRetry;
  final bool compact;

  const AppErrorView({
    super.key,
    required this.error,
    this.stack,
    required this.page,
    this.onRetry,
    this.compact = false,
  });

  @override
  State<AppErrorView> createState() => _AppErrorViewState();
}

class _AppErrorViewState extends State<AppErrorView> {
  @override
  void initState() {
    super.initState();
    logUserError(widget.error, widget.stack,
        page: widget.page, operation: 'load');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = friendlyError(l10n, widget.error);
    if (widget.compact) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
            child: Text(message,
                style: TextStyle(color: Theme.of(context).colorScheme.error))),
        if (widget.onRetry != null)
          TextButton(onPressed: widget.onRetry, child: Text(l10n.tryAgain)),
      ]);
    }
    return ErrorState(
      message: message,
      retryLabel: l10n.tryAgain,
      onRetry: widget.onRetry,
    );
  }
}
