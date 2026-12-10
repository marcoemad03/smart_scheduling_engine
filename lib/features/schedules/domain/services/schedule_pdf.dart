import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';

/// Words the printed page needs, already in the reader's language.
class SchedulePdfLabels {
  final String title;
  final String employee;
  final String off;
  final String hours;
  final String printedOn;
  final List<String> dayHeaders; // 7 entries, first day of the week first

  const SchedulePdfLabels({
    required this.title,
    required this.employee,
    required this.off,
    required this.hours,
    required this.printedOn,
    required this.dayHeaders,
  });
}

String _two(int n) => n.toString().padLeft(2, '0');
String _time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// One landscape table: a row per person who works that week, a column per
/// day, and each cell lists that day's shifts with their area. Long teams
/// continue on the next page with the header repeated.
Future<Uint8List> buildSchedulePdf({
  required WeeklySchedule schedule,
  required Map<String, String> employeeNames,
  required Map<String, String> areaNames,
  required SchedulePdfLabels labels,
  required ByteData font,
  bool rtl = false,
}) async {
  final ttf = pw.Font.ttf(font);
  final theme = pw.ThemeData.withFont(base: ttf, bold: ttf);
  final start = DateTime(schedule.weekStartDate.year,
      schedule.weekStartDate.month, schedule.weekStartDate.day);

  int dayIndex(DateTime d) =>
      DateTime(d.year, d.month, d.day).difference(start).inDays;

  final byPerson = <String, List<List<ScheduleAssignment>>>{};
  for (final a in schedule.assignments) {
    final i = dayIndex(a.startDateTime);
    if (i < 0 || i > 6) continue;
    byPerson
        .putIfAbsent(a.employeeId, () => List.generate(7, (_) => []))[i]
        .add(a);
  }
  final people = byPerson.keys.toList()
    ..sort((a, b) => (employeeNames[a] ?? a).compareTo(employeeNames[b] ?? b));

  double hoursOf(String id) => byPerson[id]!
      .expand((d) => d)
      .fold(0.0, (s, a) => s + a.duration.inMinutes / 60);

  String cell(List<ScheduleAssignment> shifts) {
    if (shifts.isEmpty) return labels.off;
    final sorted = [...shifts]
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return sorted
        .map((a) =>
            '${_time(a.startDateTime)}-${_time(a.endDateTime)}\n${areaNames[a.areaId] ?? ''}')
        .join('\n');
  }

  String hours(double h) =>
      h == h.roundToDouble() ? h.toStringAsFixed(0) : h.toStringAsFixed(1);

  final header = [labels.employee, ...labels.dayHeaders, labels.hours];
  final rows = [
    for (final id in people)
      [
        employeeNames[id] ?? id,
        for (final day in byPerson[id]!) cell(day),
        hours(hoursOf(id)),
      ]
  ];

  // Columns run right-to-left for Arabic readers.
  List<T> ordered<T>(List<T> row) => rtl ? row.reversed.toList() : row;
  final widths = ordered<pw.TableColumnWidth>([
    const pw.FlexColumnWidth(2.2),
    for (var i = 0; i < 7; i++) const pw.FlexColumnWidth(1.6),
    const pw.FlexColumnWidth(0.8),
  ]);

  final doc = pw.Document(theme: theme, title: labels.title);
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4.landscape,
    margin: const pw.EdgeInsets.all(24),
    textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    header: (_) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Text(labels.title, style: const pw.TextStyle(fontSize: 16)),
    ),
    footer: (ctx) => pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(labels.printedOn,
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        pw.Text('${ctx.pageNumber} / ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
      ],
    ),
    build: (_) => [
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
        columnWidths: {
          for (var i = 0; i < widths.length; i++) i: widths[i],
        },
        children: [
          pw.TableRow(
            repeat: true,
            decoration: const pw.BoxDecoration(color: PdfColors.grey200),
            children: [
              for (final h in ordered(header))
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(h, style: const pw.TextStyle(fontSize: 9)),
                ),
            ],
          ),
          for (final r in rows)
            pw.TableRow(children: [
              for (final c in ordered(r))
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(c,
                      style: pw.TextStyle(
                          fontSize: 8,
                          color: c == labels.off
                              ? PdfColors.grey600
                              : PdfColors.black)),
                ),
            ]),
        ],
      ),
    ],
  ));
  return doc.save();
}
