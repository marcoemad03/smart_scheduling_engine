import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/notifications/data/push_service.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Asks once, right after the first sign-in on a device, whether to turn on
/// notifications. The answer (yes or not now) is remembered per user, so the
/// question never comes back; the Notifications page can still turn them on.
class PushPrompt extends ConsumerStatefulWidget {
  const PushPrompt({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushPrompt> createState() => _PushPromptState();
}

class _PushPromptState extends ConsumerState<PushPrompt> {
  /// Users already checked in this page load (the shell is rebuilt per route).
  static final Set<String> _checked = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAsk());
  }

  static String _key(String uid) => 'push_asked_$uid';

  Future<void> _maybeAsk() async {
    if (!kIsWeb) return;
    final String uid;
    try {
      uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (_) {
      return;
    }
    if (uid.isEmpty || !_checked.add(uid)) return;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_key(uid)) ?? false) return;

    final service = ref.read(pushServiceProvider);
    final status = await service.status();
    // Already on or blocked: nothing to ask. Unsupported (e.g. an iPhone tab
    // not yet added to the Home Screen): ask later, when it can work.
    if (status != PushStatus.off) {
      if (status != PushStatus.unsupported) {
        await prefs.setBool(_key(uid), true);
      }
      return;
    }
    final employeeId = await ref.read(linkedEmployeeIdProvider.future);
    if (!mounted || employeeId.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    Future<PushStatus>? enabling;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: Text(l10n.puAskTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.puWhy),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.puAskHint,
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.puAskLater)),
          FilledButton(
              onPressed: () {
                // Start right inside the tap: browsers only show their own
                // permission prompt in answer to a tap.
                enabling = service.enable(employeeId);
                Navigator.pop(ctx);
              },
              child: Text(l10n.puAskAllow)),
        ],
      ),
    );
    // Saved whatever the answer, a tap outside included: ask only once.
    await prefs.setBool(_key(uid), true);
    if (enabling == null) return;

    final result = await enabling!;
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

  @override
  Widget build(BuildContext context) => widget.child;
}
