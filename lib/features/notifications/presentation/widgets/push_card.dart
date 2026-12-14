import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/local_notify.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/push_service.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Lets an employee turn on phone/desktop notifications for this device.
/// [compact] hides the card once notifications are on (for the dashboard).
class PushCard extends ConsumerStatefulWidget {
  const PushCard({super.key, this.compact = false});

  final bool compact;

  @override
  ConsumerState<PushCard> createState() => _PushCardState();
}

class _PushCardState extends ConsumerState<PushCard> {
  bool _busy = false;

  Future<void> _enable() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final result = await ref
        .read(pushServiceProvider)
        .enable(ref.read(currentEmployeeIdProvider));
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(pushStatusProvider);
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(
          content: Text(result == PushStatus.on
              ? l10n.puOnDone
              : result == PushStatus.blocked
                  ? l10n.puBlocked
                  : l10n.puFailed)));
  }

  Future<void> _showHow() async {
    final l10n = AppLocalizations.of(context)!;
    final again = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.notifications_outlined),
        title: Text(l10n.puHowTitle),
        content: Text(l10n.puHowSteps),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.puCheckAgain)),
        ],
      ),
    );
    if (again != true || !mounted) return;
    final now = await ref.read(pushServiceProvider).status();
    if (!mounted) return;
    if (now == PushStatus.blocked) {
      ref.invalidate(pushStatusProvider);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.puBlocked)));
      return;
    }
    await _enable();
  }

  Future<void> _test() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final shown =
        await showLocalNotification(l10n.puTestTitle, l10n.puTestBody);
    var filed = true;
    try {
      await ref
          .read(pushServiceProvider)
          .requestServerTest(l10n.puServerTitle, l10n.puServerBody);
    } catch (_) {
      filed = false;
    }
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(shown && filed ? l10n.puTestSent : l10n.puFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = ref.watch(pushStatusProvider).valueOrNull;
    final iphone = kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    final Widget? banner = switch (status) {
      null => null,
      PushStatus.on => widget.compact
          ? null
          : InfoBanner(
              tone: Tone.success,
              icon: Icons.notifications_active_outlined,
              message: l10n.puOn,
              actionLabel: l10n.puTest,
              onAction: _test,
            ),
      PushStatus.off => InfoBanner(
          tone: Tone.info,
          icon: Icons.notifications_outlined,
          title: l10n.puTitle,
          message: l10n.puWhy,
          actionLabel: _busy ? null : l10n.puTurnOn,
          onAction: _busy ? null : _enable,
        ),
      // The browser will not ask again after a "Block": explain how to
      // allow it, then check and finish turning it on (F22).
      PushStatus.blocked => InfoBanner(
          tone: Tone.warning,
          icon: Icons.notifications_off_outlined,
          message: l10n.puBlocked,
          actionLabel: l10n.puHowButton,
          onAction: _showHow,
        ),
      // An iPhone only gets web notifications from a Home Screen app.
      PushStatus.unsupported when iphone => InfoBanner(
          tone: Tone.info,
          icon: Icons.ios_share,
          title: l10n.puTitle,
          message: l10n.puIphone,
        ),
      PushStatus.unsupported => kIsWeb && !widget.compact
          ? InfoBanner(
              tone: Tone.neutral,
              icon: Icons.notifications_off_outlined,
              message: l10n.puUnsupported,
            )
          : null,
    };
    if (banner == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: banner,
    );
  }
}
