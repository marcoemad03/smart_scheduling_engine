import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/features/presence/data/location_source.dart';
import 'package:reception_workforce_scheduler/features/presence/data/presence_repository.dart';
import 'package:reception_workforce_scheduler/features/presence/domain/presence.dart';

/// Takes one position when the employee app opens, comes back to the
/// foreground, every [every] while open, and on check-in/out. Nothing runs
/// when the app is closed, and nothing is ever asked of the employee.
class PresenceSighter {
  PresenceSighter(this._ref);
  final Ref _ref;

  static const every = Duration(minutes: 10);

  /// Readings closer together than this (open + resume) are skipped.
  static const minGap = Duration(minutes: 1);

  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  DateTime? _last;
  bool _busy = false;

  /// Starts the open/resume/timer readings (once per session).
  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(every, (_) => sight());
    _lifecycle = AppLifecycleListener(onResume: () => sight());
    unawaited(sight());
  }

  /// One reading now. [kind] check-in/out always records, even right after
  /// another reading.
  Future<void> sight({SightingKind kind = SightingKind.open}) async {
    final now = DateTime.now();
    if (kind == SightingKind.open &&
        (_busy || (_last != null && now.difference(_last!) < minGap))) {
      return;
    }
    _busy = true;
    try {
      final employeeId = await _ref.read(linkedEmployeeIdProvider.future);
      if (employeeId.isEmpty) return;
      final repo = _ref.read(presenceRepositoryProvider);
      final place = await repo.place();
      if (!place.isSet) return; // the admin has not set the hospital yet
      final fix = await _ref.read(locationSourceProvider).current();
      await repo.record(
          employeeId: employeeId, place: place, fix: fix, kind: kind);
      _last = now;
    } catch (_) {
      // Best effort: the next open or tick tries again.
    } finally {
      _busy = false;
    }
  }

  void dispose() {
    _timer?.cancel();
    _lifecycle?.dispose();
  }
}

final presenceSighterProvider = Provider<PresenceSighter>((ref) {
  ref.watch(authEpochProvider);
  final s = PresenceSighter(ref);
  ref.onDispose(s.dispose);
  return s;
});
