import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';

/// Clock-in/out reminder options, stored in `systemSettings/reminders`.
/// The server-side sender (tools/notifier) reads them and writes back when it
/// last ran.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = true,
    this.minutesBeforeStart = 5,
    this.minutesBeforeEnd = 5,
    this.lastRunAt,
  });

  final bool enabled;
  final int minutesBeforeStart;
  final int minutesBeforeEnd;
  final DateTime? lastRunAt;

  /// The sender checks every minute; no run for half an hour means it
  /// stopped and pushes are not going out (F1).
  bool isStale(DateTime now) =>
      lastRunAt != null &&
      now.difference(lastRunAt!) > const Duration(minutes: 30);

  static const maxMinutes = 180;

  factory ReminderSettings.fromMap(Map<String, dynamic>? d) {
    if (d == null) return const ReminderSettings();
    int minutes(Object? v) => ((v as num?)?.toInt() ?? 5).clamp(1, maxMinutes);
    return ReminderSettings(
      enabled: d['enabled'] as bool? ?? true,
      minutesBeforeStart: minutes(d['minutesBeforeStart']),
      minutesBeforeEnd: minutes(d['minutesBeforeEnd']),
      lastRunAt: (d['lastRunAt'] as Timestamp?)?.toDate(),
    );
  }
}

class ReminderSettingsRepository {
  ReminderSettingsRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection('systemSettings').doc('reminders');

  Stream<ReminderSettings> watch() =>
      _doc.snapshots().map((s) => ReminderSettings.fromMap(s.data()));

  /// Saves only the admin's choices; the sender's status fields stay intact.
  Future<void> save({
    required bool enabled,
    required int minutesBeforeStart,
    required int minutesBeforeEnd,
  }) =>
      _doc.set({
        'enabled': enabled,
        'minutesBeforeStart':
            minutesBeforeStart.clamp(1, ReminderSettings.maxMinutes),
        'minutesBeforeEnd':
            minutesBeforeEnd.clamp(1, ReminderSettings.maxMinutes),
        'updatedAt': Timestamp.now(),
      }, SetOptions(merge: true));
}

final reminderSettingsRepositoryProvider = Provider<ReminderSettingsRepository>(
    (ref) => ReminderSettingsRepository(ref.watch(firebaseFirestoreProvider)));

final reminderSettingsProvider = StreamProvider<ReminderSettings>((ref) {
  ref.watch(authEpochProvider);
  return ref.watch(reminderSettingsRepositoryProvider).watch();
});
