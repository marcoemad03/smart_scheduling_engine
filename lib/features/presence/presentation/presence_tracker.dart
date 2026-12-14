import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/features/presence/data/location_source.dart';
import 'package:reception_workforce_scheduler/features/presence/data/presence_repository.dart';
import 'package:reception_workforce_scheduler/features/presence/data/presence_sighter.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Wraps the employee app: explains once, in one line, why the location is
/// read, asks the browser/OS once, then lets [PresenceSighter] take a
/// reading on open, on return and every few minutes.
class PresenceTracker extends ConsumerStatefulWidget {
  const PresenceTracker({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PresenceTracker> createState() => _PresenceTrackerState();
}

class _PresenceTrackerState extends ConsumerState<PresenceTracker> {
  static String _key(String uid) => 'presence_note_$uid';

  /// Users already started this page load (the shell is rebuilt per route).
  static final Set<String> _started = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _begin(ref.read(currentUidProvider)));
  }

  Future<void> _begin(String uid) async {
    if (uid.isEmpty || !_started.add(uid)) return;
    final sighter = ref.read(presenceSighterProvider);
    final source = ref.read(locationSourceProvider);
    try {
      final place = await ref.read(presenceRepositoryProvider).place();
      if (!place.isSet) {
        _started.remove(uid); // look again on the next page
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      if (!(prefs.getBool(_key(uid)) ?? false)) {
        if (!await _waitForFreeScreen() || !mounted) {
          _started.remove(uid); // the next page shows the note
          return;
        }
        final asking = await _explain(source);
        await prefs.setBool(_key(uid), true);
        await asking;
      }
      sighter.start();
    } catch (_) {
      _started.remove(uid); // never in the employee's way; try again later
    }
  }

  /// Waits (up to a minute) until no other dialog, such as the
  /// notifications question, is open.
  Future<bool> _waitForFreeScreen() async {
    for (var i = 0; i < 30; i++) {
      if (!mounted) return false;
      if (ModalRoute.of(context)?.isCurrent ?? true) return true;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  /// Shows the one-line note; the browser's own question starts inside the
  /// tap (browsers only show it in answer to a tap).
  Future<Future<bool>?> _explain(LocationSource source) async {
    final l10n = AppLocalizations.of(context)!;
    Future<bool>? asking;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.location_on_outlined),
        content: Text(l10n.prNote, textAlign: TextAlign.center),
        actions: [
          FilledButton(
              onPressed: () {
                asking = source.allowed(ask: true);
                Navigator.pop(ctx);
              },
              child: Text(l10n.prNoteOk)),
        ],
      ),
    );
    return asking;
  }

  @override
  Widget build(BuildContext context) {
    // The shell can appear a moment before sign-in has finished.
    ref.listen(currentUidProvider, (_, uid) => _begin(uid));
    return widget.child;
  }
}
