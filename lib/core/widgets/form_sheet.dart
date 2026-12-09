import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Width from which a form opens as a centred dialog; below it, as a bottom
/// sheet that uses the whole phone width.
const double kFormDialogBreakpoint = 700;

/// Opens [builder]'s form as a dialog on wide screens and as a bottom sheet on
/// narrow ones. The form itself (a [FormSheetContent]) provides the title,
/// scrolling body and the sticky action bar, so it never overflows a phone.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double maxWidth = 560,
}) {
  final wide = MediaQuery.sizeOf(context).width >= kFormDialogBreakpoint;
  if (wide) {
    return showDialog<T>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.92,
          ),
          child: builder(ctx),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: builder(ctx),
    ),
  );
}

/// Title, scrollable [child] and a sticky action bar. Put it at the root of the
/// widget passed to [showFormSheet].
class FormSheetContent extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget child;
  final Widget actions;

  const FormSheetContent({
    super.key,
    required this.title,
    this.icon,
    required this.child,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.sm),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
            child: child,
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: actions,
        ),
      ],
    );
  }
}

/// Cancel + Save. While [saving] the save button shows progress and both are
/// disabled, so a double tap cannot save twice. [error] is shown above them.
class FormActions extends StatelessWidget {
  final bool saving;
  final String? error;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final String? saveLabel;

  const FormActions({
    super.key,
    required this.saving,
    required this.onSave,
    required this.onCancel,
    this.error,
    this.saveLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          InfoBanner(tone: Tone.danger, message: error!),
          const SizedBox(height: AppSpacing.md),
        ],
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            TextButton(
              onPressed: saving ? null : onCancel,
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: saving ? null : onSave,
              child: saving
                  ? Row(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(l10n.fxSaving),
                    ])
                  : Text(saveLabel ?? l10n.save),
            ),
          ],
        ),
      ],
    );
  }
}
