import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/constants/enums.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/leaves/domain/entities/leave_request.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/entities/schedule_entities.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/gap_finder.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/schedule_generator.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

String _hm(int m) =>
    '${((m % 1440) ~/ 60).toString().padLeft(2, '0')}:${((m % 1440) % 60).toString().padLeft(2, '0')}';

String _num(double v) => v.toStringAsFixed(v % 1 == 0 ? 0 : 1);

/// Opens the two-step smart builder: choose how to build, review, apply.
Future<void> showSmartBuilder(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _SmartBuilderDialog(),
  );
}

/// Opens the gap list: every understaffed slot with the best people to fill it.
Future<void> showGapFixer(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _GapFixerSheet(),
  );
}

/// Opens the best-available list for one specific gap (a single seat).
Future<void> showGapCandidates(
    BuildContext context, ScheduleGap gap, String areaName) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext)!;
      final theme = Theme.of(sheetContext);
      final time = '${_hm(gap.startMinute)}–${_hm(gap.endMinute)}';
      return Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.sbGapTitle(areaName, time),
                style: theme.textTheme.titleLarge),
            Text(DateFormat('EEEE d MMM').format(gap.date),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.sbTapToAssign,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: _Candidates(
                  gap: gap,
                  onAssigned: () => Navigator.of(sheetContext).pop(),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Applies [plan] to the draft and offers Undo. Shared by the wizard and the
/// gap list's "fill all" button.
void _applyWithUndo(
  BuildContext context,
  WidgetRef ref,
  GenerationResult plan,
) {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final vm = ref.read(schedulerViewModelProvider.notifier);
  final before = List<ScheduleAssignment>.from(
      ref.read(schedulerViewModelProvider).schedule?.assignments ?? const []);
  vm.applyPlan(plan);
  messenger
    ..clearSnackBars()
    ..showTop(SnackBar(
      content: Text(l10n.sbApplied),
      duration: MediaQuery.accessibleNavigationOf(context)
          ? const Duration(seconds: 30)
          : const Duration(seconds: 8),
      action: SnackBarAction(
        label: l10n.boardUndo,
        onPressed: () => vm.restoreAssignments(before),
      ),
    ));
}

enum _Mode { fill, rebuild }

class _SmartBuilderDialog extends ConsumerStatefulWidget {
  const _SmartBuilderDialog();

  @override
  ConsumerState<_SmartBuilderDialog> createState() =>
      _SmartBuilderDialogState();
}

class _SmartBuilderDialogState extends ConsumerState<_SmartBuilderDialog> {
  late _Mode _mode;
  final Set<String> _excluded = {};
  GenerationResult? _plan;
  int _existingBefore = 0;

  @override
  void initState() {
    super.initState();
    final existing =
        ref.read(schedulerViewModelProvider).schedule?.assignments.length ?? 0;
    _mode = existing > 0 ? _Mode.fill : _Mode.rebuild;
  }

  void _preview() {
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final plan = vm.previewPlan(
      keepExisting: _mode == _Mode.fill,
      excludedEmployeeIds: _excluded,
    );
    setState(() {
      _plan = plan;
      _existingBefore =
          ref.read(schedulerViewModelProvider).schedule?.assignments.length ??
              0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return Dialog(
      insetPadding: narrow
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: narrow ? const RoundedRectangleBorder() : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 680,
          maxHeight: narrow ? double.infinity : 760,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xl, AppSpacing.lg, AppSpacing.sm, AppSpacing.sm),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.sbTitle, style: theme.textTheme.titleLarge),
                        Text(l10n.sbStepOf(_plan == null ? 1 : 2),
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.cancel,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(
                value: _plan == null ? 0.5 : 1, minHeight: 3),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child:
                    _plan == null ? _chooseStep(context) : _reviewStep(context),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _plan == null
                  ? _chooseActions(context)
                  : _reviewActions(context),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── step 1 ─────────────────────────

  Widget _chooseStep(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final existing = state.schedule?.assignments.length ?? 0;
    final active = state.employees.where((e) => e.isActive).toList();
    final blocks = state.availabilities.where((b) => !b.isAvailable).length;
    final leaves =
        state.leaves.where((l) => l.status == LeaveStatus.approved).length;
    final included = active.where((e) => !_excluded.contains(e.id)).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.sbChooseTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        _ModeCard(
          selected: _mode == _Mode.fill,
          enabled: existing > 0,
          icon: Icons.playlist_add_check,
          title: l10n.sbModeFill,
          body: l10n.sbModeFillDesc,
          onTap: () => setState(() => _mode = _Mode.fill),
        ),
        const SizedBox(height: AppSpacing.sm),
        _ModeCard(
          selected: _mode == _Mode.rebuild,
          enabled: true,
          icon: Icons.auto_fix_high,
          title: l10n.sbModeRebuild,
          body: l10n.sbModeRebuildDesc,
          onTap: () => setState(() => _mode = _Mode.rebuild),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(l10n.sbChecksTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            StatusPill(
                label: l10n.sbCheckAreas(state.areas.length),
                tone: state.areas.isEmpty ? Tone.warning : Tone.neutral,
                icon: Icons.room_outlined),
            StatusPill(
                label: l10n.sbCheckNeeds(state.staffingRequirements.length),
                tone: state.staffingRequirements.isEmpty
                    ? Tone.warning
                    : Tone.neutral,
                icon: Icons.badge_outlined),
            StatusPill(
                label: l10n.sbCheckPeople(included),
                tone: included == 0 ? Tone.warning : Tone.neutral,
                icon: Icons.people_outline),
            StatusPill(
                label: l10n.sbCheckLeaves(leaves),
                tone: Tone.neutral,
                icon: Icons.beach_access_outlined),
            StatusPill(
                label: l10n.sbCheckBlocks(blocks),
                tone: Tone.neutral,
                icon: Icons.event_busy_outlined),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.sbRulesNote,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: AppSpacing.lg),
        Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(l10n.sbPeopleTitle),
            subtitle: Text(l10n.sbPeopleCount(included, active.length)),
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(l10n.sbPeopleHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final e in active)
                      FilterChip(
                        label: Text(e.fullName),
                        selected: !_excluded.contains(e.id),
                        onSelected: (v) => setState(() {
                          v ? _excluded.remove(e.id) : _excluded.add(e.id);
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chooseActions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(schedulerViewModelProvider);
    final ready = state.areas.isNotEmpty &&
        state.staffingRequirements.isNotEmpty &&
        state.employees.any((e) => e.isActive && !_excluded.contains(e.id));
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton.icon(
          icon: const Icon(Icons.visibility_outlined),
          label: Text(l10n.sbPreview),
          onPressed: ready ? _preview : null,
        ),
      ],
    );
  }

  // ───────────────────────── step 2 ─────────────────────────

  Widget _reviewStep(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final plan = _plan!;
    final names = {for (final e in state.employees) e.id: e.fullName};
    final areaNames = {for (final a in state.areas) a.areaId: a.name};
    final settingsLimit = state.settings?.maxWeeklyHours ?? 48;
    final limits = {
      for (final e in state.employees)
        e.id: e.maxWeeklyHours > 0 ? e.maxWeeklyHours : settingsLimit
    };

    final cov = plan.coverageReport;
    final errors = plan.conflicts
        .where((c) => c.severity == ConflictSeverity.error)
        .length;
    final added = plan.draft.assignments.length - _existingBefore;
    final missing = cov.totalMissing;
    final stats = [...plan.employeeStats]
      ..sort((a, b) => b.totalHours.compareTo(a.totalHours));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.sbReviewTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        InfoBanner(
          tone: missing == 0 && errors == 0 ? Tone.success : Tone.warning,
          title: l10n.sbCoverage(cov.coveragePercentage.toStringAsFixed(0)),
          message:
              missing == 0 ? l10n.sbResultFull : l10n.sbResultPartial(missing),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            StatusPill(
                label: l10n.sbAdded(added < 0 ? 0 : added),
                tone: Tone.info,
                icon: Icons.add_circle_outline),
            StatusPill(
                label: l10n.sbConflictsN(errors),
                tone: errors == 0 ? Tone.success : Tone.danger,
                icon: errors == 0
                    ? Icons.check_circle_outline
                    : Icons.error_outline),
          ],
        ),
        if (stats.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.sbFairness, style: theme.textTheme.titleMedium),
          Text(l10n.sbFairnessHint,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          for (final s in stats)
            _HoursBar(
              name: names[s.employeeId] ?? '—',
              hours: s.totalHours,
              limit: limits[s.employeeId] ?? settingsLimit,
            ),
        ],
        if (plan.unfilled.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.sbUnfilledTitle, style: theme.textTheme.titleMedium),
          Text(l10n.sbUnfilledHint,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          for (final u in plan.unfilled.take(12))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.person_add_alt,
                  color: AppColors.of(context).warning),
              title: Text(areaNames[u.areaId] ?? u.areaId),
              subtitle: Text(
                  '${DateFormat('EEE d MMM').format(u.date)} · ${u.windowLabel}'),
              trailing: Text(l10n.sbGapMissing(u.missing)),
            ),
        ],
      ],
    );
  }

  Widget _reviewActions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.arrow_back),
          label: Text(l10n.sbBack),
          onPressed: () => setState(() => _plan = null),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.check),
          label: Text(l10n.sbApply),
          onPressed: () {
            final plan = _plan!;
            final nav = Navigator.of(context);
            final host = nav.context;
            nav.pop();
            _applyWithUndo(host, ref, plan);
          },
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  final bool selected;
  final bool enabled;
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  const _ModeCard({
    required this.selected,
    required this.enabled,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final fg = enabled ? c.onSurface : c.onSurface.withValues(alpha: 0.5);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? c.primaryContainer : c.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                  color: selected ? c.primary : c.outlineVariant,
                  width: selected ? 2 : 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: selected ? c.primary : fg),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: theme.textTheme.titleSmall?.copyWith(
                              color: selected ? c.onPrimaryContainer : fg)),
                      const SizedBox(height: 2),
                      Text(body,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: selected
                                  ? c.onPrimaryContainer
                                  : c.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle, color: c.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HoursBar extends StatelessWidget {
  final String name;
  final double hours;
  final double limit;

  const _HoursBar(
      {required this.name, required this.hours, required this.limit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ratio = limit <= 0 ? 0.0 : (hours / limit).clamp(0.0, 1.0);
    final near = ratio >= 0.95;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                color: near
                    ? AppColors.of(context).warning
                    : theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.surfaceContainerHigh,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 92,
            child: Text(l10n.sbHoursAfter(_num(hours), _num(limit)),
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── gap fixer ─────────────────────────

class _GapFixerSheet extends ConsumerWidget {
  const _GapFixerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(schedulerViewModelProvider);
    final coverage = state.weekCoverage;
    final gaps = coverage == null ? <ScheduleGap>[] : findGaps(coverage);
    final areaNames = {for (final a in state.areas) a.areaId: a.name};

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(l10n.sbGapsTitle,
                      style: theme.textTheme.titleLarge)),
              if (gaps.isNotEmpty)
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(l10n.sbAutoFillAll),
                  onPressed: () {
                    final plan = ref
                        .read(schedulerViewModelProvider.notifier)
                        .previewPlan(keepExisting: true);
                    if (plan == null) return;
                    final host = Navigator.of(context).context;
                    Navigator.pop(context);
                    _applyWithUndo(host, ref, plan);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (gaps.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: InfoBanner(tone: Tone.success, message: l10n.sbGapsEmpty),
            )
          else ...[
            Text(l10n.sbTapToAssign,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.md),
            for (final g in gaps)
              _GapTile(
                key: ValueKey(
                    '${g.date}-${g.areaId}-${g.startMinute}-${g.endMinute}'),
                gap: g,
                areaName: areaNames[g.areaId] ?? g.areaId,
              ),
          ],
        ],
      ),
    );
  }
}

class _GapTile extends ConsumerWidget {
  final ScheduleGap gap;
  final String areaName;

  const _GapTile({super.key, required this.gap, required this.areaName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final time = '${_hm(gap.startMinute)}–${_hm(gap.endMinute)}';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          childrenPadding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
          title: Text(l10n.sbGapTitle(areaName, time),
              style: theme.textTheme.titleSmall),
          subtitle: Text(DateFormat('EEEE d MMM').format(gap.date)),
          trailing: StatusPill(
              label: l10n.sbGapMissing(gap.missing),
              tone: Tone.warning,
              icon: Icons.person_add_alt),
          children: [_Candidates(gap: gap)],
        ),
      ),
    );
  }
}

class _Candidates extends ConsumerWidget {
  final ScheduleGap gap;
  final VoidCallback? onAssigned;
  const _Candidates({required this.gap, this.onAssigned});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // Watching keeps the ranking in step with every assignment just made.
    ref.watch(schedulerViewModelProvider);
    final vm = ref.read(schedulerViewModelProvider.notifier);
    final candidates = vm.suggestForGap(gap);

    if (candidates.isEmpty) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(l10n.sbNoCandidates,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      );
    }

    return Column(
      children: [
        for (final c in candidates)
          ListTile(
            contentPadding: EdgeInsets.zero,
            minVerticalPadding: 8,
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                  c.employee.fullName.isEmpty
                      ? '?'
                      : c.employee.fullName.characters.first.toUpperCase(),
                  style:
                      TextStyle(color: theme.colorScheme.onPrimaryContainer)),
            ),
            title: Text(c.employee.fullName),
            subtitle: Text([
              l10n.sbHoursAfter(_num(c.weekHoursAfter), _num(c.weeklyLimit)),
              if (c.isPreferredArea) l10n.sbPreferred,
            ].join(' · ')),
            trailing: const Icon(Icons.add_circle_outline),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              await vm.addAssignment(
                employeeId: c.employee.id,
                areaId: gap.areaId,
                date: gap.date,
                startTime: TimeOfDay.fromDateTime(gap.start),
                endTime: TimeOfDay.fromDateTime(gap.end),
              );
              messenger
                ..clearSnackBars()
                ..showTop(SnackBar(
                    content: Text('${l10n.sbAssigned}: ${c.employee.fullName}'),
                    duration: const Duration(seconds: 3)));
              onAssigned?.call();
            },
          ),
      ],
    );
  }
}
