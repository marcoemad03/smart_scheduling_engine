import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart' show DateFormat;
import 'package:printing/printing.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_pdf.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Opens the system print dialog for the week on screen. From there the
/// manager can print it or save it as a PDF.
Future<void> printSchedule(BuildContext context, SchedulerState state) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final schedule = state.schedule;
  if (schedule == null || schedule.assignments.isEmpty) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.prNothing)));
    return;
  }
  final locale = l10n.localeName;
  final rtl = Directionality.of(context) == TextDirection.rtl;
  final week = DateFormat.yMMMd(locale).format(schedule.weekStartDate);
  final labels = SchedulePdfLabels(
    title: schedule.status == ScheduleStatus.published
        ? l10n.prTitle(week)
        : l10n.prTitleDraft(week),
    employee: l10n.inName,
    off: l10n.prOff,
    hours: l10n.inHours,
    printedOn: l10n
        .prPrinted(DateFormat.yMMMd(locale).add_Hm().format(DateTime.now())),
    dayHeaders: [
      for (var i = 0; i < 7; i++)
        DateFormat.MMMEd(locale).format(DateTime(schedule.weekStartDate.year,
            schedule.weekStartDate.month, schedule.weekStartDate.day + i)),
    ],
  );
  try {
    final font = await rootBundle.load('assets/fonts/Cairo.ttf');
    final bytes = await buildSchedulePdf(
      schedule: schedule,
      employeeNames: {for (final e in state.employees) e.id: e.fullName},
      areaNames: {for (final a in state.areas) a.areaId: a.name},
      labels: labels,
      font: font,
      rtl: rtl,
    );
    await Printing.layoutPdf(
      name:
          'schedule-${DateFormat('yyyy-MM-dd').format(schedule.weekStartDate)}.pdf',
      onLayout: (_) async => bytes,
    );
  } catch (_) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.prFailed)));
  }
}
