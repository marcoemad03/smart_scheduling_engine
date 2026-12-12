import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';

/// Meaning of a pill / banner. Always paired with an icon and a word, so the
/// color is never the only signal.
enum Tone { success, warning, danger, info, neutral }

extension ToneColors on Tone {
  Color foreground(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final x = AppColors.of(context);
    return switch (this) {
      Tone.success => x.success,
      Tone.warning => x.warning,
      Tone.danger => c.error,
      Tone.info => x.info,
      Tone.neutral => c.onSurfaceVariant,
    };
  }

  Color background(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final x = AppColors.of(context);
    return switch (this) {
      Tone.success => x.successContainer,
      Tone.warning => x.warningContainer,
      Tone.danger => c.errorContainer,
      Tone.info => x.infoContainer,
      Tone.neutral => c.surfaceContainer,
    };
  }

  IconData get defaultIcon => switch (this) {
        Tone.success => Icons.check_circle_outline,
        Tone.warning => Icons.warning_amber_rounded,
        Tone.danger => Icons.error_outline,
        Tone.info => Icons.info_outline,
        Tone.neutral => Icons.circle_outlined,
      };
}

/// Centers page content in a readable column with responsive side padding.
class PageContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final bool scroll;

  const PageContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.contentMaxWidth,
    this.scroll = true,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = width < 600 ? AppSpacing.lg : AppSpacing.xl;
    final content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: EdgeInsets.all(pad), child: child),
      ),
    );
    return scroll ? SingleChildScrollView(child: content) : content;
  }
}

/// A titled surface. The default building block for page sections.
class SectionCard extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Text(title!, style: theme.textTheme.titleMedium),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Small rounded label: icon + word, tinted by [tone].
class StatusPill extends StatelessWidget {
  final String label;
  final Tone tone;
  final IconData? icon;

  /// Lines the label may use; above 1 the pill becomes a rounded box so a
  /// whole sentence fits instead of being cut off.
  final int maxLines;

  const StatusPill({
    super.key,
    required this.label,
    this.tone = Tone.neutral,
    this.icon,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final fg = tone.foreground(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.background(context),
        borderRadius: BorderRadius.circular(maxLines > 1 ? AppRadius.md : 999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 2 : 0),
            child: Icon(icon ?? tone.defaultIcon, size: 14, color: fg),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: fg, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline banner for conditions that must stay visible (not a snackbar).
class InfoBanner extends StatelessWidget {
  final Tone tone;
  final IconData? icon;
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const InfoBanner({
    super.key,
    this.tone = Tone.info,
    this.icon,
    this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = tone.foreground(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tone.background(context),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? tone.defaultIcon, color: fg, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title!,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(color: theme.colorScheme.onSurface)),
                Text(message,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurface)),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: fg),
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Nothing here yet" — always explains what the page is for and offers the
/// next action, instead of a blank area.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(icon,
                    size: 32, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(message!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Failed-to-load view with a retry. Never shows the raw exception.
class ErrorState extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  const ErrorState({
    super.key,
    required this.message,
    required this.retryLabel,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: message,
      actionLabel: onRetry == null ? null : retryLabel,
      onAction: onRetry,
    );
  }
}
