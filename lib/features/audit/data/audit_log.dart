import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';

/// One line of "who changed what". Append-only (see firestore.rules).
class AuditEntry {
  final String action; // save | delete | publish | unpublish
  final String entity; // employee | area | shift | staffing | schedule
  final String label;
  final String byEmail;
  final DateTime at;

  const AuditEntry({
    required this.action,
    required this.entity,
    required this.label,
    required this.byEmail,
    required this.at,
  });
}

/// Records a change without ever delaying or failing the change itself.
void logAudit(
    FirebaseFirestore db, String action, String entity, String label) {
  var uid = '';
  var email = '';
  try {
    final user = FirebaseAuth.instance.currentUser;
    uid = user?.uid ?? '';
    email = user?.email ?? '';
  } catch (_) {
    // Firebase not initialised (tests): log without an actor.
  }
  unawaited(db.collection('auditLog').add({
    'action': action,
    'entity': entity,
    'label': label,
    'byUid': uid,
    'byEmail': email,
    'at': Timestamp.now(),
  }).then<void>((_) {}, onError: (_) {}));
}

final auditLogProvider = StreamProvider<List<AuditEntry>>((ref) {
  ref.watch(authEpochProvider);
  return ref
      .watch(firebaseFirestoreProvider)
      .collection('auditLog')
      .orderBy('at', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              AuditEntry(
                action: d.data()['action'] as String? ?? '',
                entity: d.data()['entity'] as String? ?? '',
                label: d.data()['label'] as String? ?? '',
                byEmail: d.data()['byEmail'] as String? ?? '',
                at: (d.data()['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
              )
          ]);
});
