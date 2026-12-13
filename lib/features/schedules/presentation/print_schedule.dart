import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart' show DateFormat;
import 'package:printing/printing.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/files/save_file.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_pdf.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

String _weekFile(DateTime weekStart) =>
    'schedule-${DateFormat('yyyy-MM-dd').format(weekStart)}';

/// The week's table as a PDF, in the reader's language and direction.
/// Null when there is nothing to show (the caller has told the user).
Future<Uint8List?> _schedulePdf(
    BuildContext context, SchedulerState state) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final schedule = state.schedule;
  if (schedule == null || schedule.assignments.isEmpty) {
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(content: Text(l10n.prNothing)));
    return null;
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
  final font = await rootBundle.load('assets/fonts/Cairo.ttf');
  return buildSchedulePdf(
    schedule: schedule,
    employeeNames: {for (final e in state.employees) e.id: e.fullName},
    areaNames: {for (final a in state.areas) a.areaId: a.name},
    labels: labels,
    font: font,
    rtl: rtl,
  );
}

/// Opens the system print dialog for the week on screen. From there the
/// manager can print it or save it as a PDF.
Future<void> printSchedule(BuildContext context, SchedulerState state) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = await _schedulePdf(context, state);
    if (bytes == null || state.schedule == null) return;
    await Printing.layoutPdf(
      name: '${_weekFile(state.schedule!.weekStartDate)}.pdf',
      onLayout: (_) async => bytes,
    );
  } catch (_) {
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(content: Text(l10n.prFailed)));
  }
}

/// Turns the week's table into pictures (one per printed page) that the
/// manager can post in the staff WhatsApp group.
Future<void> showScheduleImage(
    BuildContext context, SchedulerState state) async {
  final schedule = state.schedule;
  if (schedule == null || schedule.assignments.isEmpty) {
    await _schedulePdf(context, state); // shows "nothing to print"
    return;
  }
  final pdf = _schedulePdf(context, state);
  await showDialog<void>(
    context: context,
    builder: (_) => _ScheduleImageDialog(
      pdf: pdf,
      fileName: _weekFile(schedule.weekStartDate),
    ),
  );
}

/// Phones and browsers with a share sheet can send the picture straight to
/// WhatsApp; the Windows app saves it for attaching by hand.
bool get _canShare =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

class _ScheduleImageDialog extends StatefulWidget {
  const _ScheduleImageDialog({required this.pdf, required this.fileName});

  final Future<Uint8List?> pdf;
  final String fileName;

  @override
  State<_ScheduleImageDialog> createState() => _ScheduleImageDialogState();
}

class _ScheduleImageDialogState extends State<_ScheduleImageDialog> {
  // Pictures are made once when the dialog opens. Sharing happens on a
  // separate tap because browsers only allow sharing right after a tap.
  late final Future<List<Uint8List>> _pages = _render();

  Future<List<Uint8List>> _render() async {
    final pdf = await widget.pdf;
    if (pdf == null) return const [];
    final pages = <Uint8List>[];
    await for (final page in Printing.raster(pdf, dpi: 150)) {
      pages.add(await page.toPng());
    }
    return pages;
  }

  String _name(int i, int count) =>
      count == 1 ? '${widget.fileName}.png' : '${widget.fileName}-${i + 1}.png';

  Future<void> _share(List<Uint8List> pages) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(ShareParams(
        files: [
          for (var i = 0; i < pages.length; i++)
            XFile.fromData(pages[i],
                mimeType: 'image/png', name: _name(i, pages.length)),
        ],
        fileNameOverrides: [
          for (var i = 0; i < pages.length; i++) _name(i, pages.length)
        ],
        downloadFallbackEnabled: true,
      ));
    } catch (_) {
      messenger.showTop(SnackBar(content: Text(l10n.imFailed)));
    }
  }

  Future<void> _save(List<Uint8List> pages) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      String where = '';
      for (var i = 0; i < pages.length; i++) {
        where = await saveFile(_name(i, pages.length), pages[i], 'image/png');
      }
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.imSaved(where))));
    } catch (_) {
      messenger.showTop(SnackBar(content: Text(l10n.imFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Dialog(
      insetPadding: narrow ? EdgeInsets.zero : const EdgeInsets.all(24),
      shape: narrow ? const RoundedRectangleBorder() : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: 900, maxHeight: narrow ? double.infinity : 760),
        child: FutureBuilder<List<Uint8List>>(
          future: _pages,
          builder: (context, snap) {
            final pages = snap.data ?? const <Uint8List>[];
            final ready = snap.connectionState == ConnectionState.done &&
                !snap.hasError &&
                pages.isNotEmpty;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.xl,
                      AppSpacing.lg, AppSpacing.sm, AppSpacing.sm),
                  child: Row(
                    children: [
                      Icon(Icons.image_outlined,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                          child: Text(l10n.imTitle,
                              style: theme.textTheme.titleLarge)),
                      IconButton(
                        tooltip: l10n.cancel,
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: switch (snap.connectionState) {
                    ConnectionState.done when snap.hasError || pages.isEmpty =>
                      Center(child: Text(l10n.imFailed)),
                    ConnectionState.done => ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          Text(l10n.imHint,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: AppSpacing.md),
                          for (final p in pages)
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.md),
                              child: Card(
                                clipBehavior: Clip.antiAlias,
                                child: Image.memory(p,
                                    semanticLabel: l10n.imTitle),
                              ),
                            ),
                        ],
                      ),
                    _ => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: AppSpacing.md),
                            Text(l10n.imMaking),
                          ],
                        ),
                      ),
                  },
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.download_outlined),
                        label: Text(l10n.imSave),
                        onPressed: ready ? () => _save(pages) : null,
                      ),
                      if (_canShare)
                        FilledButton.icon(
                          icon: const Icon(Icons.share_outlined),
                          label: Text(l10n.imShare),
                          onPressed: ready ? () => _share(pages) : null,
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
