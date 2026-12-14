import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/schedule_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/utils/directional_icons.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/conflict_detector.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/coverage_calculator.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/dialogs/assignment_dialog.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/dialogs/bulk_and_template_dialogs.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/viewmodels/scheduler_view_model.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/gap_finder.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/conflict_panel.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/smart_builder.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/studio_board.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/week_grid.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/whatsapp_sender.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/widgets/shift_display_helper.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/conflict_text.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// The weekly schedule, organised around the question managers actually ask:
/// "who works where on this day, and is it enough?".
///
/// * Day tab: one card per area for the chosen day, with coverage at a glance.
/// * Week tab: every employee against every day, equal-width cells (no
///   horizontal scrolling, works on a phone).
class WeeklySchedulerPage extends ConsumerStatefulWidget {
  const WeeklySchedulerPage({super.key});

  @override
  ConsumerState<WeeklySchedulerPage> createState() =>
      _WeeklySchedulerPageState();
}

enum _DayHealth { empty, ok, short, issues }

class _WeeklySchedulerPageState extends ConsumerState<WeeklySchedulerPage> {
  int _dayIndex = -1;
  int _tab = 1;
  bool _tabPicked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A phone opens on one day: the whole week does not fit (F30).
    if (!_tabPicked) {
      _tabPicked = true;
      if (MediaQuery.sizeOf(context).width < 600) _tab = 0;
    }
  }

  final _alertsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(schedulerViewModelProvider);
      ref.read(schedulerViewModelProvider.notifier).loadWeek(state.weekStart);
    });
  }

  // ───────────────────────── build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A fresh editor (another user signed in) loads its week by itself.
    ref.listen(schedulerViewModelProvider.notifier, (prev, next) {
      if (!identical(prev, next)) {
        next.loadWeek(ref.read(schedulerViewModelProvider).weekStart);
      }
    });
    final state = ref.watch(schedulerViewModelProvider);
    final days = _weekDays(state.weekStart);
    if (_dayIndex < 0) _dayIndex = _initialDayIndex(days);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.weeklyScheduleTitle),
        actions: const [PageHelpButton(), SizedBox(width: AppSpacing.sm)],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_tab == 2 && state.schedule != null)
            StudioTray(day: days[_dayIndex.clamp(0, 6)]),
          if (state.hasUnsavedChanges)
            _UnsavedBar(onSave: _save, published: state.isPublished),
        ],
      ),
      body: _body(context, state, days),
    );
  }

  Widget _body(
      BuildContext context, SchedulerState state, List<DateTime> days) {
    final l10n = AppLocalizations.of(context)!;
    if (state.isLoading && state.schedule == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null && state.schedule == null) {
      return AppErrorView(
        error: state.error!,
        page: 'schedule',
        onRetry: () => ref
            .read(schedulerViewModelProvider.notifier)
            .loadWeek(state.weekStart),
      );
    }

    final employeeNames = {for (final e in state.employees) e.id: e.fullName};
    final areaNames = {for (final a in state.areas) a.areaId: a.name};
    final allConflicts = <ScheduleConflict>[
      for (final c in state.conflictsByAssignment.values) ...c,
      ...state.staffingConflicts,
    ];

    return Column(
      children: [
        if (state.isLoading) const LinearProgressIndicator(minHeight: 3),
        Expanded(
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _weekBar(context, state),
                const SizedBox(height: AppSpacing.lg),
                _nextStep(context, state, allConflicts),
                const SizedBox(height: AppSpacing.lg),
                _actions(context, state),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                          value: 0,
                          icon: const Icon(Icons.today_outlined),
                          label: Text(l10n.boardTabDay)),
                      ButtonSegment(
                          value: 1,
                          icon: const Icon(Icons.view_week_outlined),
                          label: Text(l10n.boardTabWeek)),
                      ButtonSegment(
                          value: 2,
                          icon: const Icon(Icons.swipe),
                          label: Text(l10n.boardTabStudio)),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (s) => setState(() => _tab = s.first),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_tab == 0) ...[
                  _dayStrip(context, state, days),
                  const SizedBox(height: AppSpacing.lg),
                  _dayView(context, state, days, employeeNames),
                ] else if (_tab == 2) ...[
                  _dayStrip(context, state, days),
                  const SizedBox(height: AppSpacing.lg),
                  StudioBoard(
                    day: days[_dayIndex.clamp(0, 6)],
                    onOpenAssignment: (a) =>
                        _showAssignmentMenu(context, state, a),
                    onAddManual: (areaId) => _showAddDialog(
                        context, state, days[_dayIndex.clamp(0, 6)],
                        areaId: areaId),
                  ),
                ] else if (state.employees.isEmpty)
                  _weekView(context, state, days)
                else
                  WeekGrid(
                    days: days,
                    onOpenAssignment: (a) =>
                        _showAssignmentMenu(context, state, a),
                    onAddShift: (emp, day) =>
                        _showAddDialog(context, state, day, employeeId: emp.id),
                    onOpenDay: (i) => setState(() {
                      _dayIndex = i;
                      _tab = 0;
                    }),
                  ),
                const SizedBox(height: AppSpacing.xl),
                Text(l10n.boardAlertsSection,
                    key: _alertsKey,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                ConflictPanel(
                  conflicts: allConflicts,
                  employeeNames: employeeNames,
                  areaNames: areaNames,
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────── header pieces ─────────────────────────

  Widget _weekBar(BuildContext context, SchedulerState state) {
    final l10n = AppLocalizations.of(context)!;
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final end = state.weekStart.add(const Duration(days: 6));
    final status = state.schedule?.status ?? ScheduleStatus.draft;
    final (label, tone, icon) = switch (status) {
      ScheduleStatus.published when state.hasUnpublishedEdits => (
          l10n.statusPublishedEdited,
          Tone.warning,
          Icons.edit_note
        ),
      ScheduleStatus.published => (
          l10n.statusPublished,
          Tone.success,
          Icons.public
        ),
      ScheduleStatus.archived => (
          l10n.statusArchived,
          Tone.neutral,
          Icons.inventory_2_outlined
        ),
      ScheduleStatus.draft => (l10n.statusDraft, Tone.warning, Icons.edit_note),
    };
    final loc = l10n.localeName;
    final range = state.weekStart.month == end.month
        ? '${DateFormat('d', loc).format(state.weekStart)} – '
            '${DateFormat('d MMMM y', loc).format(end)}'
        : '${DateFormat('d MMMM', loc).format(state.weekStart)} – '
            '${DateFormat('d MMMM y', loc).format(end)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The week and its arrows sit together on one line.
        Row(
          children: [
            IconButton.outlined(
              icon: Icon(DirectionalIcons.chevronBackward(context)),
              onPressed: () => vm.changeWeek(-1),
            ),
            Expanded(
              child: Text(
                range,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton.outlined(
              icon: Icon(DirectionalIcons.chevronForward(context)),
              onPressed: () => vm.changeWeek(1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: () {
                setState(() => _dayIndex = -1);
                vm.loadWeek(DateTimeUtils.getStartOfWeek(DateTime.now()));
              },
              child: Text(l10n.boardThisWeek),
            ),
            StatusPill(label: label, tone: tone, icon: icon),
            if (state.hasUnsavedChanges)
              StatusPill(
                  label: l10n.unsavedChanges,
                  tone: Tone.warning,
                  icon: Icons.edit),
          ],
        ),
      ],
    );
  }

  /// Tells the manager what to do next, based on the real state of the week.
  Widget _nextStep(BuildContext context, SchedulerState state,
      List<ScheduleConflict> conflicts) {
    final l10n = AppLocalizations.of(context)!;
    final assignments = state.schedule?.assignments ?? const [];
    final setupMissing = state.areas.isEmpty ||
        state.employees.isEmpty ||
        state.shiftTemplates.isEmpty ||
        state.staffingRequirements.isEmpty;
    final errors =
        conflicts.where((c) => c.severity == ConflictSeverity.error).length;
    final published = state.schedule?.status == ScheduleStatus.published;

    if (setupMissing) {
      return InfoBanner(
        tone: Tone.warning,
        title: l10n.boardSetupMissingTitle,
        message: l10n.boardSetupMissingBody,
        actionLabel: l10n.boardSetupAction,
        onAction: () => context.go('/admin'),
      );
    }
    if (assignments.isEmpty) {
      return InfoBanner(
        tone: Tone.info,
        icon: Icons.auto_fix_high,
        title: l10n.boardEmptyTitle,
        message: l10n.boardEmptyBody,
        actionLabel: l10n.sbTitle,
        onAction: () => showSmartBuilder(context),
      );
    }
    // Edits employees have not received stay visible even when gaps or
    // problems take the main banner (F13).
    final edits = state.hasUnpublishedEdits
        ? InfoBanner(
            tone: Tone.warning,
            icon: Icons.campaign_outlined,
            title: l10n.boardEditsTitle,
            message: l10n.boardEditsBody,
            actionLabel: l10n.publishChanges,
            onAction: _publish,
          )
        : null;
    Widget withEdits(Widget main) => edits == null
        ? main
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [edits, const SizedBox(height: AppSpacing.sm), main],
          );

    final gapCount =
        state.weekCoverage == null ? 0 : findGaps(state.weekCoverage!).length;
    if (errors == 0 && gapCount > 0) {
      return withEdits(InfoBanner(
        tone: Tone.warning,
        icon: Icons.person_add_alt,
        title: l10n.sbGapsBanner(gapCount),
        message: l10n.sbGapsBannerBody,
        actionLabel: l10n.sbGapsAction,
        onAction: () => showGapFixer(context),
      ));
    }
    if (conflicts.isNotEmpty) {
      return withEdits(InfoBanner(
        tone: errors > 0 ? Tone.danger : Tone.warning,
        title: l10n.boardIssuesTitle(conflicts.length),
        message: l10n.boardIssuesSplit(errors, conflicts.length - errors),
        actionLabel: l10n.boardIssuesShow,
        onAction: () {
          final target = _alertsKey.currentContext;
          if (target != null) {
            Scrollable.ensureVisible(target,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 300));
          }
        },
      ));
    }
    if (edits != null) return edits;
    if (published) {
      return InfoBanner(
        tone: Tone.success,
        icon: Icons.public,
        title: l10n.boardPublishedTitle,
        message: l10n.boardPublishedBody,
      );
    }
    return InfoBanner(
      tone: Tone.success,
      title: l10n.boardReadyTitle,
      message: l10n.boardReadyBody,
    );
  }

  Widget _actions(BuildContext context, SchedulerState state) {
    final l10n = AppLocalizations.of(context)!;
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final published = state.schedule?.status == ScheduleStatus.published;
    final busy = state.isLoading;
    final days = _weekDays(state.weekStart);

    Future<void> run(Future<void> Function() f) =>
        _guard(context, f, operation: 'unpublish');
    // On a phone only the main actions stay as buttons; the rest move into
    // "More" so the schedule is not pushed below the fold (F30).
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final canClear = !busy && !(state.schedule?.assignments.isEmpty ?? true);
    Future<void> unpublish() async {
      if (await confirmUnpublish(context)) run(vm.unpublish);
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (!narrow)
          FilledButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.sbTitle),
            onPressed: busy ? null : () => showSmartBuilder(context),
          ),
        if (published && state.hasUnpublishedEdits)
          FilledButton.icon(
            icon: const Icon(Icons.campaign_outlined),
            label: Text(l10n.publishChanges),
            onPressed: busy ? null : _publish,
          ),
        state.hasUnsavedChanges && !published
            ? FilledButton.icon(
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.saveDraft),
                onPressed: busy ? null : _save,
              )
            : OutlinedButton.icon(
                icon: const Icon(Icons.save_outlined),
                label: Text(published ? l10n.saveEdits : l10n.saveDraft),
                onPressed: busy || (published && !state.hasUnsavedChanges)
                    ? null
                    : _save,
              ),
        if (!narrow)
          OutlinedButton.icon(
            icon: const Icon(Icons.delete_sweep_outlined),
            label: Text(l10n.clearWeek),
            onPressed: canClear ? () => _clearWeek(context) : null,
          ),
        if (published) ...[
          if (!narrow)
            OutlinedButton.icon(
              icon: const Icon(Icons.unpublished_outlined),
              label: Text(l10n.unpublish),
              onPressed: busy ? null : unpublish,
            ),
        ] else
          FilledButton.tonalIcon(
            icon: const Icon(Icons.publish_outlined),
            label: Text(l10n.publish),
            onPressed: busy ? null : _publish,
          ),
        MenuAnchor(
          menuChildren: [
            if (narrow) ...[
              MenuItemButton(
                leadingIcon: const Icon(Icons.auto_awesome),
                onPressed: busy ? null : () => showSmartBuilder(context),
                child: Text(l10n.sbTitle),
              ),
              MenuItemButton(
                leadingIcon: const Icon(Icons.delete_sweep_outlined),
                onPressed: canClear ? () => _clearWeek(context) : null,
                child: Text(l10n.clearWeek),
              ),
              if (published)
                MenuItemButton(
                  leadingIcon: const Icon(Icons.unpublished_outlined),
                  onPressed: busy ? null : unpublish,
                  child: Text(l10n.unpublish),
                ),
            ],
            MenuItemButton(
              leadingIcon: const Icon(Icons.content_copy_outlined),
              onPressed: () => run(vm.copyPreviousWeek),
              child: Text(l10n.copyPrevWeek),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.group_add_outlined),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => BulkAssignDialog(
                  date: days[_dayIndex.clamp(0, 6)],
                  employees: state.employees,
                  areas: state.areas,
                ),
              ),
              child: Text(l10n.bulkAssign),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.bookmark_border),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => TemplateDialog(
                  employees: state.employees,
                  areas: state.areas,
                ),
              ),
              child: Text(l10n.templates),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.person_add_alt),
              onPressed: () => showGapFixer(context),
              child: Text(l10n.sbGapsTitle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.assignment_ind_outlined),
              onPressed: () => context.go('/admin/schedule-report'),
              child: Text(l10n.reportTitle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.chat),
              onPressed: () => showWhatsAppSender(context),
              child: Text(l10n.waTitle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.fact_check_outlined),
              onPressed: () => _validate(context),
              child: Text(l10n.validate),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.library_add_outlined),
              onPressed: () => run(vm.newVersion),
              child: Text(l10n.newVersion),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.grid_view_outlined),
              onPressed: () => context.go('/admin/builder'),
              child: Text(l10n.boardAreaView),
            ),
          ],
          builder: (context, controller, _) => OutlinedButton.icon(
            icon: const Icon(Icons.more_horiz),
            label: Text(l10n.boardMoreActions),
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
          ),
        ),
      ],
    );
  }

  // ───────────────────────── day strip ─────────────────────────

  Widget _dayStrip(
      BuildContext context, SchedulerState state, List<DateTime> days) {
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  right: i == 6 ? 0 : 4), // symmetric gap, mirrored by Row
              child: StudioDayDropTarget(
                day: days[i],
                child: _DayChip(
                  day: days[i],
                  health: _dayHealth(state, days[i], i),
                  selected: i == _dayIndex,
                  isToday: _sameDay(days[i], DateTime.now()),
                  onTap: () => setState(() => _dayIndex = i),
                ),
              ),
            ),
          ),
      ],
    );
  }

  _DayHealth _dayHealth(SchedulerState state, DateTime day, int index) {
    final assignments = _assignmentsOn(state, day);
    if (assignments.isEmpty) return _DayHealth.empty;
    final hasError = assignments.any((a) =>
        (state.conflictsByAssignment[a.id] ?? const []).any((c) =>
            c.severity == ConflictSeverity.error &&
            !state.overriddenAssignmentIds.contains(a.id)));
    if (hasError) return _DayHealth.issues;
    final days = state.weekCoverage?.days;
    if (days != null && index < days.length) {
      final d = days[index];
      if (d.hasRequirements && d.status == CoverageStatus.understaffed) {
        return _DayHealth.short;
      }
    }
    return _DayHealth.ok;
  }

  // ───────────────────────── day view ─────────────────────────

  Widget _dayView(BuildContext context, SchedulerState state,
      List<DateTime> days, Map<String, String> employeeNames) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final day = days[_dayIndex.clamp(0, 6)];
    final dayAssignments = _assignmentsOn(state, day)
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    final coverage = (state.weekCoverage?.days.length ?? 0) > _dayIndex
        ? state.weekCoverage!.days[_dayIndex]
        : null;

    final areas = state.areas
        .where((a) =>
            a.isActive || dayAssignments.any((x) => x.areaId == a.areaId))
        .toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    // Shifts pointing at an area that no longer exists must stay visible.
    final knownAreaIds = state.areas.map((a) => a.areaId).toSet();
    final orphans =
        dayAssignments.where((a) => !knownAreaIds.contains(a.areaId)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(DateFormat('EEEE, MMM d').format(day),
                  style: theme.textTheme.titleLarge),
            ),
            TextButton.icon(
              icon: const Icon(Icons.copy_all_outlined, size: 18),
              label: Text(l10n.copyDay),
              onPressed: () => _showCopyDayDialog(context, state, day),
            ),
          ],
        ),
        if (dayAssignments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(l10n.boardNoShiftDay,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (areas.isEmpty)
          EmptyState(
            icon: Icons.room_outlined,
            title: l10n.boardSetupMissingTitle,
            message: l10n.boardSetupMissingBody,
            actionLabel: l10n.boardSetupAction,
            onAction: () => context.go('/admin'),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = AppSpacing.md;
              final cols = constraints.maxWidth >= 820 ? 2 : 1;
              final width = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final area in areas)
                    SizedBox(
                      width: width,
                      child: _AreaCard(
                        area: area,
                        coverage: _areaCoverage(coverage, area.areaId),
                        assignments: dayAssignments
                            .where((a) => a.areaId == area.areaId)
                            .toList(),
                        employeeNames: employeeNames,
                        conflicts: state.conflictsByAssignment,
                        onAdd: () => _showAddDialog(context, state, day,
                            areaId: area.areaId),
                        onOpen: (a) => _showAssignmentMenu(context, state, a),
                      ),
                    ),
                  if (orphans.isNotEmpty)
                    SizedBox(
                      width: width,
                      child: _AreaCard(
                        area: null,
                        coverage: null,
                        assignments: orphans,
                        employeeNames: employeeNames,
                        conflicts: state.conflictsByAssignment,
                        onAdd: null,
                        onOpen: (a) => _showAssignmentMenu(context, state, a),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  ({int required, int missing, int extra})? _areaCoverage(
      DayCoverageResult? day, String areaId) {
    if (day == null) return null;
    final items = day.intervals.where((i) => i.areaId == areaId).toList();
    if (items.isEmpty) return null;
    return (
      required: items.fold(0, (s, i) => s + i.requiredCount),
      missing: items.fold(0, (s, i) => s + i.missingCount),
      extra: items.fold(0, (s, i) => s + i.extraCount),
    );
  }

  // ───────────────────────── week view ─────────────────────────

  Widget _weekView(
      BuildContext context, SchedulerState state, List<DateTime> days) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final nameWidth = narrow ? 84.0 : 160.0;

    if (state.employees.isEmpty) {
      return EmptyState(
        icon: Icons.people_outline,
        title: l10n.boardSetupMissingTitle,
        message: l10n.boardSetupMissingBody,
        actionLabel: l10n.boardSetupAction,
        onAction: () => context.go('/admin'),
      );
    }

    Widget header() => Row(
          children: [
            SizedBox(
              width: nameWidth,
              child: Text(l10n.employee,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
            for (var i = 0; i < 7; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () => setState(() {
                    _dayIndex = i;
                    _tab = 0;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Text(DateFormat(narrow ? 'EEEEE' : 'E').format(days[i]),
                            style: theme.textTheme.labelMedium?.copyWith(
                                color: _sameDay(days[i], DateTime.now())
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700)),
                        Text('${days[i].day}',
                            style: theme.textTheme.titleSmall),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );

    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header(),
          const Divider(),
          for (final emp in state.employees)
            _weekRow(context, state, emp, days, nameWidth, narrow),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.boardWeekHint,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _weekRow(BuildContext context, SchedulerState state, Employee emp,
      List<DateTime> days, double nameWidth, bool narrow) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hours = state.schedule?.getWeeklyHoursForEmployee(emp.id) ?? 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: nameWidth,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(emp.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                      l10n.boardHours(
                          hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1)),
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(1.5),
                child: _WeekCell(
                  assignments: (state.schedule?.assignments ?? const [])
                      .where((a) =>
                          a.employeeId == emp.id &&
                          _sameDay(a.scheduledDate, days[i]))
                      .toList()
                    ..sort(
                        (a, b) => a.startDateTime.compareTo(b.startDateTime)),
                  conflicts: state.conflictsByAssignment,
                  compact: narrow,
                  onTap: () => setState(() {
                    _dayIndex = i;
                    _tab = 0;
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ───────────────────────── actions ─────────────────────────

  Future<void> _publish() async {
    final vm = ref.read(schedulerViewModelProvider.notifier);
    if (!await confirmPublish(context, ref) || !mounted) return;
    final ok = await _guard(context, vm.publish, operation: 'publish');
    if (!ok || !mounted) return;
    await askToShareAfterPublish(context, ref);
  }

  Future<void> _clearWeek(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final count =
        ref.read(schedulerViewModelProvider).schedule?.assignments.length ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_sweep_outlined),
        title: Text(l10n.clearWeekTitle),
        content: Text(l10n.clearWeekBody(count)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.clearWeekConfirm)),
        ],
      ),
    );
    if (ok != true) return;
    final removed = vm.clearWeek();
    messenger.showTop(SnackBar(
      content: Text(l10n.clearWeekDone),
      action: SnackBarAction(
          label: l10n.undo, onPressed: () => vm.restoreAssignments(removed)),
    ));
  }

  Future<void> _save() => _guard(context, () async {
        final l10n = AppLocalizations.of(context)!;
        final messenger = ScaffoldMessenger.of(context);
        final published = ref.read(schedulerViewModelProvider).isPublished;
        await ref.read(schedulerViewModelProvider.notifier).saveDraft();
        messenger.showTop(SnackBar(
            content: Text(published ? l10n.editsSaved : l10n.draftSaved)));
      });

  Future<bool> _guard(BuildContext context, Future<void> Function() action,
          {String operation = 'save'}) =>
      runScheduleAction(context, ref, action, operation: operation);

  void _validate(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final conflicts =
        ref.read(schedulerViewModelProvider.notifier).validateSchedule();
    ScaffoldMessenger.of(context).showTop(SnackBar(
      content: Text(conflicts.isEmpty
          ? l10n.noConflictsFound
          : l10n.conflictCount('${conflicts.length}')),
    ));
  }

  void _showAddDialog(BuildContext context, SchedulerState state, DateTime date,
      {String? areaId, String? employeeId}) {
    showDialog(
      context: context,
      builder: (_) => AssignmentDialog(
        initialDate: date,
        initialAreaId: areaId,
        initialEmployeeId: employeeId,
        employees: state.employees,
        areas: state.areas,
      ),
    );
  }

  void _showEditDialog(
      BuildContext context, SchedulerState state, ScheduleAssignment a) {
    showDialog(
      context: context,
      builder: (_) => AssignmentDialog(
        assignment: a,
        initialDate: a.scheduledDate,
        employees: state.employees,
        areas: state.areas,
      ),
    );
  }

  void _showAssignmentMenu(
      BuildContext context, SchedulerState state, ScheduleAssignment a) {
    final l10n = AppLocalizations.of(context)!;
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final name = state.employees
            .where((e) => e.id == a.employeeId)
            .firstOrNull
            ?.fullName ??
        '';
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(name, style: Theme.of(ctx).textTheme.titleMedium),
              subtitle: Text(ShiftDisplayHelper.formatShiftTime(a)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.edit),
              onTap: () {
                Navigator.pop(ctx);
                _showEditDialog(context, state, a);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: Text(l10n.duplicate),
              onTap: () {
                Navigator.pop(ctx);
                vm.duplicateAssignment(a.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.call_split),
              title: Text(l10n.splitShift),
              onTap: () {
                Navigator.pop(ctx);
                _showSplitDialog(context, a);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline,
                  color: Theme.of(ctx).colorScheme.error),
              title: Text(l10n.delete,
                  style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
              onTap: () {
                Navigator.pop(ctx);
                vm.deleteAssignment(a.id);
                messenger
                  ..clearSnackBars()
                  ..showTop(SnackBar(
                    content: Text(l10n.boardShiftDeleted),
                    action: SnackBarAction(
                      label: l10n.boardUndo,
                      onPressed: () => vm.addAssignment(
                        employeeId: a.employeeId,
                        areaId: a.areaId,
                        date: a.scheduledDate,
                        startTime: TimeOfDay.fromDateTime(a.startDateTime),
                        endTime: TimeOfDay.fromDateTime(a.endDateTime),
                        shiftTemplateId: a.shiftTemplateId,
                        notes: a.notes,
                      ),
                    ),
                  ));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSplitDialog(BuildContext context, ScheduleAssignment a) {
    final l10n = AppLocalizations.of(context)!;
    TimeOfDay split = TimeOfDay(
        hour: (a.startDateTime.hour + a.endDateTime.hour) ~/ 2, minute: 0);
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.splitShift),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.splitTheShiftAt),
              const SizedBox(height: AppSpacing.sm),
              InkWell(
                onTap: () async {
                  final t =
                      await showTimePicker(context: ctx, initialTime: split);
                  if (t != null) setDialog(() => split = t);
                },
                child: InputDecorator(
                  decoration: InputDecoration(labelText: l10n.splitTime),
                  child: Text(split.format(ctx)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () {
                ref
                    .read(schedulerViewModelProvider.notifier)
                    .splitShift(a.id, split);
                Navigator.pop(ctx);
              },
              child: Text(l10n.split),
            ),
          ],
        ),
      ),
    );
  }

  void _showCopyDayDialog(
      BuildContext context, SchedulerState state, DateTime from) {
    final l10n = AppLocalizations.of(context)!;
    DateTime? target = from.add(const Duration(days: 1));
    if (target.isAfter(state.weekStart.add(const Duration(days: 6)))) {
      target = _weekDays(state.weekStart).firstWhere((d) => !_sameDay(d, from));
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.copyDay),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.copyAllShiftsFrom),
            const SizedBox(height: AppSpacing.sm),
            StatefulBuilder(
              builder: (ctx2, setState) => DropdownButton<DateTime>(
                value: target,
                items: _weekDays(state.weekStart)
                    .where((d) => !_sameDay(d, from))
                    .map((d) => DropdownMenuItem(
                          value: d,
                          child: Text(DateFormat('EEE MMM d').format(d)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => target = v),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              if (target != null) {
                ref
                    .read(schedulerViewModelProvider.notifier)
                    .copyDay(from, target!);
              }
              Navigator.pop(ctx);
            },
            child: Text(l10n.copy),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── helpers ─────────────────────────

  List<ScheduleAssignment> _assignmentsOn(SchedulerState state, DateTime day) =>
      (state.schedule?.assignments ?? const [])
          .where((a) => _sameDay(a.scheduledDate, day))
          .toList();

  int _initialDayIndex(List<DateTime> days) {
    final i = days.indexWhere((d) => _sameDay(d, DateTime.now()));
    return i < 0 ? 0 : i;
  }

  List<DateTime> _weekDays(DateTime start) {
    final ws = DateTimeUtils.getStartOfWeek(start);
    return List.generate(7, (i) => ws.add(Duration(days: i)));
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ───────────────────────── small widgets ─────────────────────────

class _UnsavedBar extends StatelessWidget {
  final VoidCallback onSave;

  /// A published week saves "without publishing", not as a draft (F3).
  final bool published;
  const _UnsavedBar({required this.onSave, this.published = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Material(
      color: AppColors.of(context).warningContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Icon(Icons.edit_note, color: AppColors.of(context).warning),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(l10n.boardUnsavedBar,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurface)),
              ),
              FilledButton(
                  onPressed: onSave,
                  child: Text(published ? l10n.saveEdits : l10n.saveDraft)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final DateTime day;
  final _DayHealth health;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  const _DayChip({
    required this.day,
    required this.health,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);
    final (icon, color, word) = switch (health) {
      _DayHealth.empty => (
          Icons.radio_button_unchecked,
          c.outline,
          l10n.boardDayEmpty
        ),
      _DayHealth.ok => (Icons.check_circle, x.success, l10n.boardDayOk),
      _DayHealth.short => (
          Icons.warning_amber_rounded,
          x.warning,
          l10n.boardDayShort
        ),
      _DayHealth.issues => (Icons.error, c.error, l10n.boardDayIssues),
    };
    final fg = selected ? c.onPrimary : c.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: '${DateFormat('EEEE, MMM d').format(day)}, $word',
      excludeSemantics: true,
      child: Material(
        color: selected ? c.primary : c.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: isToday && !selected ? c.primary : c.outlineVariant,
                width: isToday && !selected ? 2 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(DateFormat('E').format(day),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: theme.textTheme.labelMedium?.copyWith(
                        color: selected ? c.onPrimary : c.onSurfaceVariant)),
                Text('${day.day}',
                    style: theme.textTheme.titleMedium?.copyWith(color: fg)),
                const SizedBox(height: 2),
                Icon(icon, size: 16, color: selected ? c.onPrimary : color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  final ReceptionArea? area;
  final ({int required, int missing, int extra})? coverage;
  final List<ScheduleAssignment> assignments;
  final Map<String, String> employeeNames;
  final Map<String, List<ScheduleConflict>> conflicts;
  final VoidCallback? onAdd;
  final void Function(ScheduleAssignment) onOpen;

  const _AreaCard({
    required this.area,
    required this.coverage,
    required this.assignments,
    required this.employeeNames,
    required this.conflicts,
    required this.onAdd,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    Widget pill() {
      final cov = coverage;
      if (cov == null) {
        return StatusPill(
            label: l10n.boardCoverageNone,
            tone: Tone.neutral,
            icon: Icons.remove_circle_outline);
      }
      if (cov.missing > 0) {
        return StatusPill(
            label: l10n.boardCoverageMissing(cov.missing),
            tone: Tone.warning,
            icon: Icons.person_add_alt);
      }
      if (cov.extra > 0) {
        return StatusPill(
            label: l10n.boardCoverageExtra(cov.extra),
            tone: Tone.info,
            icon: Icons.groups_outlined);
      }
      return StatusPill(
          label: l10n.boardCoverageOk,
          tone: Tone.success,
          icon: Icons.check_circle_outline);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(area?.name ?? '—',
                      style: theme.textTheme.titleMedium),
                ),
                if (area != null) pill(),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (assignments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(l10n.boardNobodyYet,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              )
            else
              for (final a in assignments)
                _ShiftRow(
                  assignment: a,
                  name: employeeNames[a.employeeId] ?? '—',
                  conflicts: conflicts[a.id] ?? const [],
                  onTap: () => onOpen(a),
                ),
            if (onAdd != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(l10n.boardAddPerson),
                  onPressed: onAdd,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShiftRow extends StatelessWidget {
  final ScheduleAssignment assignment;
  final String name;
  final List<ScheduleConflict> conflicts;
  final VoidCallback onTap;

  const _ShiftRow({
    required this.assignment,
    required this.name,
    required this.conflicts,
    required this.onTap,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.first.isEmpty ? '' : parts.first.characters.first;
    final second = parts.length > 1 ? parts.last.characters.first : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);
    final a = assignment;
    final hasError = conflicts.any((k) => k.severity == ConflictSeverity.error);
    final hours = a.duration.inMinutes / 60;
    final accent = a.isOvernight ? x.night : c.primary;
    final accentBg = a.isOvernight ? x.nightContainer : c.primaryContainer;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: accentBg,
                child: Text(_initials,
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: accent, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Icon(
                            a.isOvernight
                                ? Icons.nightlight_round
                                : Icons.schedule,
                            size: 14,
                            color: c.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            ShiftDisplayHelper.formatShiftTime(a),
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: c.onSurfaceVariant),
                          ),
                        ),
                        if (a.isLongShift) ...[
                          const SizedBox(width: 6),
                          Text('· ${l10n.longShift}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: c.onSurfaceVariant)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (conflicts.isNotEmpty)
                Tooltip(
                  message: conflictText(l10n, conflicts.first),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      hasError ? Icons.error : Icons.warning_amber_rounded,
                      size: 20,
                      color: hasError ? c.error : x.warning,
                    ),
                  ),
                ),
              Text(
                l10n.boardHours(hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1)),
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: c.onSurfaceVariant),
              ),
              Icon(Icons.more_vert, size: 18, color: c.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCell extends StatelessWidget {
  final List<ScheduleAssignment> assignments;
  final Map<String, List<ScheduleConflict>> conflicts;
  final bool compact;
  final VoidCallback onTap;

  const _WeekCell({
    required this.assignments,
    required this.conflicts,
    required this.compact,
    required this.onTap,
  });

  static String _h(DateTime d) => d.minute == 0
      ? '${d.hour}'
      : '${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  static String _hhmm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final x = AppColors.of(context);

    final hasError = assignments.any((a) => (conflicts[a.id] ?? const [])
        .any((k) => k.severity == ConflictSeverity.error));
    final hasWarn = !hasError &&
        assignments.any((a) => (conflicts[a.id] ?? const []).isNotEmpty);
    final overnight = assignments.any((a) => a.isOvernight);

    final Color bg;
    final Color fg;
    if (assignments.isEmpty) {
      bg = c.surfaceContainerLow;
      fg = c.onSurfaceVariant;
    } else if (hasError) {
      bg = c.errorContainer;
      fg = c.onErrorContainer;
    } else if (hasWarn) {
      bg = x.warningContainer;
      fg = c.onSurface;
    } else if (overnight) {
      bg = x.nightContainer;
      fg = c.onSurface;
    } else {
      bg = c.primaryContainer;
      fg = c.onPrimaryContainer;
    }

    final style = theme.textTheme.labelSmall?.copyWith(
        color: fg, fontWeight: FontWeight.w700, fontSize: compact ? 10 : 12);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: assignments.isEmpty
                ? Text('—', style: style)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final a in assignments.take(2))
                        Text(
                          compact
                              ? '${_h(a.startDateTime)}–${_h(a.endDateTime)}'
                              : '${_hhmm(a.startDateTime)}–${_hhmm(a.endDateTime)}',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: style,
                        ),
                      if (assignments.length > 2)
                        Text('+${assignments.length - 2}', style: style),
                      if (hasError || hasWarn)
                        Icon(
                            hasError
                                ? Icons.error
                                : Icons.warning_amber_rounded,
                            size: 12,
                            color: fg),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
