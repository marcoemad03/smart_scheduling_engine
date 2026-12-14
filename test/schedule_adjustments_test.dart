import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/models/schedule_assignment_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/data/schedule_adjustments.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';

// F27 / F23: approving a leave or a swap changes the saved week.

final weekStart = DateTimeUtils.getStartOfWeek(DateTime(2030, 1, 8));
final day1 = weekStart.add(const Duration(days: 2)); // Monday
final day2 = weekStart.add(const Duration(days: 3)); // Tuesday
String get weekId => '${weekStart.year}-${weekStart.month}-${weekStart.day}';

Employee _emp(String id) => Employee(
      id: id,
      firstName: id,
      lastName: '',
      email: '$id@x.com',
      phone: '',
      hireDate: DateTime(2020),
      maxWeeklyHours: 60,
      isActive: true,
      daysOff: const [],
    );

ScheduleAssignment _shift(
        String id, String who, DateTime day, int from, int hours) =>
    ScheduleAssignment(
      id: id,
      employeeId: who,
      areaId: 'booking',
      scheduledDate: day,
      startDateTime: day.add(Duration(hours: from)),
      endDateTime: day.add(Duration(hours: from + hours)),
      shiftTemplateId: 't$from',
      createdBy: 'test',
      updatedBy: 'test',
    );

Future<FakeFirebaseFirestore> _seed({bool pending = true}) async {
  final db = FakeFirebaseFirestore();
  for (final id in ['sara', 'omar', 'mona']) {
    await db.collection('employees').doc(id).set(_emp(id).toFirestoreMap());
  }
  final shifts = [
    _shift('a1', 'sara', day1, 8, 8), // Mon 08-16
    _shift('a2', 'sara', day2, 8, 8), // Tue 08-16
    _shift('a3', 'omar', day1, 16, 8), // Mon 16-24
  ];
  final maps = [
    for (final s in shifts) ScheduleAssignmentModel.fromDomain(s).toJson()
  ];
  final old = Timestamp.fromDate(DateTime(2020));
  final week = db.collection('weeklySchedules').doc(weekId);
  await week.set({
    'assignments': maps,
    'status': 'published',
    'updatedAt': old,
  });
  if (pending) {
    await week
        .collection('pending')
        .doc('edits')
        .set({'assignments': maps, 'updatedAt': old});
  }
  await db.collection('attendance').doc('att-a1').set({'employeeId': 'sara'});
  await db.collection('attendance').doc('att-a2').set({
    'employeeId': 'sara',
    'actualCheckIn': Timestamp.fromDate(day2.add(const Duration(hours: 8))),
  });
  return db;
}

LeaveRequest _leave() => LeaveRequest(
      requestId: 'l1',
      employeeId: 'sara',
      type: LeaveType.vacation,
      startDateTime: day1,
      endDateTime: day2.add(const Duration(hours: 23, minutes: 59)),
      status: LeaveStatus.pending,
      notes: '',
      adminNotes: '',
      approvedBy: '',
      approvedAt: DateTime(2000),
      createdAt: DateTime(2029),
    );

Future<List<Map<String, dynamic>>> _assignments(FakeFirebaseFirestore db,
    {bool pending = false}) async {
  var ref = db.collection('weeklySchedules').doc(weekId);
  final doc = pending
      ? await ref.collection('pending').doc('edits').get()
      : await ref.get();
  return [
    for (final a in doc.data()!['assignments'] as List)
      Map<String, dynamic>.from(a as Map)
  ];
}

void main() {
  test('leave: lists the shifts in the period with free colleagues only',
      () async {
    final db = await _seed();
    final shifts = await ScheduleAdjustments(db, actorId: 'boss')
        .shiftsDuringLeave(_leave());
    expect(shifts.map((s) => s.shift.id), ['a1', 'a2']);
    // Omar works 16-24 right after a1, so 08-24 would be a 16-hour double.
    expect(shifts.first.options.map((c) => c.employee.id), ['mona']);
    // Omar ends at midnight: 08:00 Tuesday leaves him only 8 hours of rest.
    expect(shifts.last.options.map((c) => c.employee.id), ['mona']);
  });

  test('leave: handed-over shifts move, the rest become gaps, in both docs',
      () async {
    final db = await _seed();
    final gaps = await ScheduleAdjustments(db, actorId: 'boss')
        .applyLeave(_leave(), replacements: {'a1': 'mona'});
    expect(gaps, 1);
    for (final pending in [false, true]) {
      final list = await _assignments(db, pending: pending);
      final byId = {for (final a in list) a['assignmentId']: a};
      expect(byId.keys, unorderedEquals(['a1', 'a3']));
      expect(byId['a1']!['employeeId'], 'mona');
      expect(byId['a1']!['updatedBy'], 'boss');
    }
    final week = await db.collection('weeklySchedules').doc(weekId).get();
    expect((week.data()!['updatedAt'] as Timestamp).toDate().year,
        greaterThan(2020),
        reason: 'an open editor must notice the change');
    // Planned attendance follows; a record with a check-in stays as history.
    final att1 = await db.collection('attendance').doc('att-a1').get();
    expect(att1.data()!['employeeId'], 'mona');
    final att2 = await db.collection('attendance').doc('att-a2').get();
    expect(att2.exists, isTrue);
  });

  test('swap: says why the asked colleague cannot take it', () async {
    final db = await _seed(pending: false);
    final plan = await ScheduleAdjustments(db, actorId: 'boss').planSwap(
      assignmentId: 'a3',
      shiftStart: day1.add(const Duration(hours: 16)),
      requestedEmployeeId: 'sara',
    );
    expect(plan.shift?.id, 'a3');
    expect(plan.requestedBlocker, AssignBlocker.dailyHours);
    expect(plan.options.map((c) => c.employee.id), ['mona']);
  });

  test('swap: moves the shift to the colleague', () async {
    final db = await _seed(pending: false);
    await ScheduleAdjustments(db, actorId: 'boss').moveShift(
      assignmentId: 'a3',
      shiftStart: day1.add(const Duration(hours: 16)),
      toEmployeeId: 'mona',
    );
    final a3 =
        (await _assignments(db)).firstWhere((a) => a['assignmentId'] == 'a3');
    expect(a3['employeeId'], 'mona');
  });

  test('swap: a shift that is gone fails clearly', () async {
    final db = await _seed(pending: false);
    final adj = ScheduleAdjustments(db, actorId: 'boss');
    final plan = await adj.planSwap(assignmentId: 'zz', shiftStart: day1);
    expect(plan.shift, isNull);
    expect(
      () => adj.moveShift(
          assignmentId: 'zz', shiftStart: day1, toEmployeeId: 'mona'),
      throwsStateError,
    );
  });

  test('F16: removing an employee clears both docs and planned attendance',
      () async {
    final db = await _seed();
    final removed = await ScheduleAdjustments(db, actorId: 'boss')
        .removeEmployeeShifts('sara');
    expect(removed, 2);
    for (final pending in [false, true]) {
      final ids = (await _assignments(db, pending: pending))
          .map((a) => a['assignmentId']);
      expect(ids, ['a3']);
    }
    expect((await db.collection('attendance').doc('att-a1').get()).exists,
        isFalse);
    expect(
        (await db.collection('attendance').doc('att-a2').get()).exists, isTrue,
        reason: 'a record with a check-in is history');
  });
}
