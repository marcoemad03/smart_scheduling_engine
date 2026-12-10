import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_pdf.dart';

void main() {
  final font =
      ByteData.sublistView(File('assets/fonts/Cairo.ttf').readAsBytesSync());

  WeeklySchedule week(int people) {
    final start = DateTime(2027, 1, 4);
    return WeeklySchedule(
      id: 'w',
      weekStartDate: start,
      weekEndDate: start.add(const Duration(days: 6)),
      version: 1,
      status: ScheduleStatus.published,
      createdBy: 'x',
      assignments: [
        for (var p = 0; p < people; p++)
          for (var d = 0; d < 5; d++)
            ScheduleAssignment(
              id: '$p-$d',
              employeeId: 'e$p',
              areaId: 'a1',
              startDateTime: start.add(Duration(days: d, hours: 22)),
              endDateTime: start.add(Duration(days: d + 1, hours: 6)),
              scheduledDate: start.add(Duration(days: d)),
              createdBy: 'x',
              updatedBy: 'x',
            ),
      ],
    );
  }

  for (final rtl in [false, true]) {
    test('builds a multi-page PDF (${rtl ? 'Arabic' : 'English'})', () async {
      final bytes = await buildSchedulePdf(
        schedule: week(60),
        employeeNames: {
          for (var p = 0; p < 60; p++) 'e$p': rtl ? 'منى علي $p' : 'Mona Ali $p'
        },
        areaNames: {'a1': rtl ? 'الطوارئ' : 'Emergency'},
        labels: SchedulePdfLabels(
          title: rtl ? 'جدول أسبوع 4 يناير' : 'Schedule, week of Jan 4',
          employee: rtl ? 'الموظف' : 'Employee',
          off: '-',
          hours: rtl ? 'الساعات' : 'Hours',
          printedOn: 'printed',
          dayHeaders: List.generate(7, (i) => 'D$i'),
        ),
        font: font,
        rtl: rtl,
      );
      final text = String.fromCharCodes(bytes.take(8));
      expect(text, startsWith('%PDF'));
      // 60 people do not fit on one landscape page.
      final pages = RegExp(r'/Type\s*/Page\b')
          .allMatches(String.fromCharCodes(bytes))
          .length;
      expect(pages, greaterThan(1));
    });
  }
}
