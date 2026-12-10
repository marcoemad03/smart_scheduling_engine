import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/error_reporter.dart';
import 'package:reception_workforce_scheduler/features/settings/data/backup_service.dart';

void main() {
  test('a backup holds the data, history included, as plain JSON', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('areas').doc('a1').set({'name': 'ER', 'orderIndex': 1});
    await db.collection('weeklySchedules').doc('w1').set({
      'status': 'published',
      'weekStartDate': Timestamp.fromDate(DateTime.utc(2027, 1, 4)),
    });
    await db
        .collection('weeklySchedules')
        .doc('w1')
        .collection('versions')
        .doc('v1')
        .set({'version': 1});
    await db.collection('users').doc('u1').set({'role': 'admin'});

    final json = jsonDecode(await exportBackup(db, now: DateTime.utc(2027)))
        as Map<String, dynamic>;
    final c = json['collections'] as Map<String, dynamic>;
    expect(c['areas']['a1']['name'], 'ER');
    expect(c['weeklySchedules']['w1']['weekStartDate'],
        '2027-01-04T00:00:00.000Z');
    expect(c['weeklySchedules']['w1/versions']['v1']['version'], 1);
    expect(c.containsKey('users'), isFalse);
    expect(json['exportedAt'], '2027-01-01T00:00:00.000Z');
  });

  group('error reports', () {
    test('only signed-in users report, each error once', () async {
      final db = FakeFirebaseFirestore();
      var uid = '';
      final r = ErrorReporter(db, uid: () => uid, platform: 'test');
      await r.report('boom', StackTrace.current);
      expect((await db.collection('errorReports').get()).docs, isEmpty);

      uid = 'u1';
      await r.report('boom', StackTrace.current);
      await r.report('boom', StackTrace.current);
      await r.report('x' * 900, null);
      final docs = (await db.collection('errorReports').get()).docs;
      expect(docs, hasLength(2));
      expect(docs.every((d) => d['uid'] == 'u1'), isTrue);
      expect(docs.every((d) => (d['message'] as String).length <= 500), isTrue);
    });

    test('a flood is capped per session', () async {
      final db = FakeFirebaseFirestore();
      final r = ErrorReporter(db, uid: () => 'u1', platform: 'test');
      for (var i = 0; i < 50; i++) {
        await r.report('error $i', null);
      }
      expect((await db.collection('errorReports').get()).docs, hasLength(10));
    });
  });
}
