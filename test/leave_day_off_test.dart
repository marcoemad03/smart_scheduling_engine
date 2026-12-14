import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/features/leaves/data/leaves_repository.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';

// F24: a day off is a field, never English text inside the notes.

Map<String, dynamic> _doc(String notes, {bool? dayOff}) => {
      'employeeId': 'e1',
      'type': 'personal',
      'startDateTime': Timestamp.fromDate(DateTime(2030, 1, 1)),
      'endDateTime': Timestamp.fromDate(DateTime(2030, 1, 1, 23)),
      'status': 'pending',
      'notes': notes,
      if (dayOff != null) 'isDayOff': dayOff,
    };

void main() {
  test('old requests: the [Day off] prefix becomes the flag', () {
    final r = LeaveRemoteDataSource.fromDoc('l1', _doc('[Day off] wedding'));
    expect(r.isDayOff, isTrue);
    expect(r.notes, 'wedding');
  });

  test('new requests store the flag and keep the notes clean', () async {
    final db = FakeFirebaseFirestore();
    final vm = LeaveViewModel(LeaveRemoteDataSource(firestore: db),
        employeeId: 'e1', adminMode: false);
    addTearDown(vm.dispose);
    await vm.submit(
      type: LeaveType.personal,
      startDateTime: DateTime(2030, 1, 1),
      endDateTime: DateTime(2030, 1, 1, 23),
      notes: 'wedding',
      isDayOff: true,
    );
    final d = (await db.collection('leaveRequests').get()).docs.single.data();
    expect(d['notes'], 'wedding');
    expect(d['isDayOff'], isTrue);
    expect(LeaveRemoteDataSource.fromDoc('x', d).isDayOff, isTrue);
  });

  test('a normal leave is not a day off', () {
    expect(LeaveRemoteDataSource.fromDoc('l', _doc('trip')).isDayOff, isFalse);
  });
}
