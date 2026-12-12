import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/features/availability/domain/entities/availability_block.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/settings/domain/entities/system_settings.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';

ScheduleAssignment _a(String id, DateTime start, DateTime end,
    {String employeeId = 'e1', String areaId = 'window'}) {
  return ScheduleAssignment(
    id: id,
    employeeId: employeeId,
    areaId: areaId,
    startDateTime: start,
    endDateTime: end,
    scheduledDate: DateTime(start.year, start.month, start.day),
    createdBy: 't',
    updatedBy: 't',
  );
}

DateTime _monday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - (now.weekday - 1));
}

AvailabilityBlock _block({
  required DateTime start,
  required DateTime end,
  bool recurring = false,
  List<int> days = const [],
}) {
  return AvailabilityBlock(
    availabilityId: 'b',
    employeeId: 'e1',
    startDateTime: start,
    endDateTime: end,
    isAvailable: false,
    isRecurring: recurring,
    recurrenceDays: days,
    createdAt: DateTime(2020),
  );
}

void main() {
  group('CoverageCalculator overnight windows', () {
    test('covering less than half of the night => NOT covered', () {
      final monday = _monday();
      final template = ShiftTemplateEntity(
        templateId: 'night',
        name: 'Night',
        startMinute: 1320, // 22:00
        durationMinutes: 480, // -> 06:00
        isNightShift: true,
        colorValue: 0,
        isActive: true,
        createdAt: DateTime(2020),
        updatedAt: DateTime(2020),
      );
      final requirement = resolveRequirements([
        StaffingRequirementEntity(
          requirementId: 'r',
          areaId: 'window',
          dayOfWeek: 1,
          shiftTemplateId: 'night',
          requiredCount: 1,
        )
      ], [
        template
      ]);

      // Somebody covers only Tuesday 03:00-06:00: 3 of the 8 night hours.
      final tuesday = monday.add(const Duration(days: 1));
      final result = const CoverageCalculator().calculateForDay(
        day: monday,
        assignments: [
          _a('a', tuesday.add(const Duration(hours: 3)),
              tuesday.add(const Duration(hours: 6))),
        ],
        requirements: requirement,
      );

      expect(result.totalScheduled, 0);
      expect(result.totalMissing, 1);

      // 00:00-06:00 is 6 of 8 hours, more than half: it counts.
      final most = const CoverageCalculator().calculateForDay(
        day: monday,
        assignments: [
          _a('b', tuesday, tuesday.add(const Duration(hours: 6))),
        ],
        requirements: requirement,
      );
      expect(most.totalScheduled, 1);
    });
  });

  group('ScheduleAssignment.isOvernight', () {
    test('ending exactly at midnight is not overnight', () {
      final d = _monday();
      expect(
          _a('x', d.add(const Duration(hours: 16)),
                  d.add(const Duration(hours: 24)))
              .isOvernight,
          isFalse);
    });

    test('running past midnight is overnight', () {
      final d = _monday();
      expect(
          _a('x', d.add(const Duration(hours: 22)),
                  d.add(const Duration(hours: 30)))
              .isOvernight,
          isTrue);
    });
  });

  group('AvailabilityBlock.overlaps', () {
    test('one-off block: partial overlap counts', () {
      final d = _monday();
      final block = _block(
          start: d.add(const Duration(hours: 9)),
          end: d.add(const Duration(hours: 12)));
      expect(
          block.overlaps(d.add(const Duration(hours: 11)),
              d.add(const Duration(hours: 15))),
          isTrue);
      expect(
          block.overlaps(d.add(const Duration(hours: 12)),
              d.add(const Duration(hours: 15))),
          isFalse);
    });

    test('recurring block repeats on its weekdays in later weeks', () {
      final d = _monday();
      // Created for a past Monday, recurs every Monday 09:00-17:00.
      final block = _block(
        start:
            d.subtract(const Duration(days: 21)).add(const Duration(hours: 9)),
        end:
            d.subtract(const Duration(days: 21)).add(const Duration(hours: 17)),
        recurring: true,
        days: const [1],
      );
      expect(
          block.overlaps(d.add(const Duration(hours: 10)),
              d.add(const Duration(hours: 12))),
          isTrue);
      // Tuesday is not a recurrence day.
      final tue = d.add(const Duration(days: 1));
      expect(
          block.overlaps(tue.add(const Duration(hours: 10)),
              tue.add(const Duration(hours: 12))),
          isFalse);
    });

    test('recurring block ending at midnight wraps instead of vanishing', () {
      final d = _monday();
      final block = _block(
        start:
            d.subtract(const Duration(days: 7)).add(const Duration(hours: 20)),
        end: d.subtract(const Duration(days: 7)),
        recurring: true,
        days: const [1],
      );
      expect(
          block.overlaps(d.add(const Duration(hours: 21)),
              d.add(const Duration(hours: 23))),
          isTrue);
    });
  });

  group('misc entities', () {
    test('WeeklySchedule.copyWith can clear publishedAt', () {
      final d = _monday();
      final s = WeeklySchedule(
        id: 'w',
        weekStartDate: d,
        weekEndDate: d.add(const Duration(days: 6)),
        version: 1,
        status: ScheduleStatus.published,
        createdBy: 't',
        publishedAt: DateTime(2024),
        assignments: const [],
      );
      expect(s.copyWith(clearPublishedAt: true).publishedAt, isNull);
      expect(s.copyWith().publishedAt, isNotNull);
    });

    test('SystemSettings.defaults is the single default set', () {
      final s = SystemSettings.defaults();
      expect(s.maxWeeklyHours, 48);
      expect(s.maxConsecutiveWorkingDays, 6);
    });
  });
}
