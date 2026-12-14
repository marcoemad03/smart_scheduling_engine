import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/features/audit/data/audit_log.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/reception_preset.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/starter_pack.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/features/shifts/data/shift_templates_repository.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/features/staffing/data/staffing_patterns.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/entities/staffing_requirement.dart';
import 'package:reception_workforce_scheduler/features/staffing/domain/staffing_grid.dart';
import 'package:reception_workforce_scheduler/features/staffing/presentation/providers/staffing_providers.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Localized full day name for an ISO weekday (1=Mon..7=Sun).
String localizedDayName(AppLocalizations l10n, int weekday) {
  final days = [
    l10n.dayMon,
    l10n.dayTue,
    l10n.dayWed,
    l10n.dayThu,
    l10n.dayFri,
    l10n.daySat,
    l10n.daySun,
  ];
  return days[weekday - 1];
}

String _clock(int minute) {
  final m = ((minute % 1440) + 1440) % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

String _window(ShiftTemplateEntity t) =>
    '${_clock(t.startMinute)}–${_clock(t.startMinute + t.durationMinutes)}';

String _hours(double h) =>
    h == h.roundToDouble() ? h.toStringAsFixed(0) : h.toStringAsFixed(1);

/// A selected cell: an ISO weekday (1..7) of one shift, inside the area that
/// is currently open.
typedef _Sel = ({String templateId, int day});

/// Staffing planner: one grid per area (shifts × days). Select cells, set the
/// headcount once, save everything together.
class StaffingRequirementsPage extends ConsumerStatefulWidget {
  const StaffingRequirementsPage({super.key});

  @override
  ConsumerState<StaffingRequirementsPage> createState() =>
      _StaffingRequirementsPageState();
}

class _StaffingRequirementsPageState
    extends ConsumerState<StaffingRequirementsPage> {
  String? _areaId;
  final _selected = <_Sel>{};
  final _draft = <String, WeekCounts>{};
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(staffingViewModelProvider.notifier).reloadAreas();
    });
  }

  // ------------------------------------------------------------ data helpers

  WeekCounts _base(Map<String, WeekCounts> grid, String key) =>
      grid[key] ?? List.filled(7, 0);

  WeekCounts _row(Map<String, WeekCounts> grid, String key) =>
      _draft[key] ?? _base(grid, key);

  int _dirtyCells(Map<String, WeekCounts> grid) {
    var n = 0;
    _draft.forEach((k, v) {
      final b = _base(grid, k);
      for (var i = 0; i < 7; i++) {
        if (v[i] != b[i]) n++;
      }
    });
    return n;
  }

  void _setCells(
      Map<String, WeekCounts> grid, Iterable<_Sel> cells, int value) {
    final v = value.clamp(0, kMaxHeadcount);
    setState(() {
      _error = null;
      for (final c in cells) {
        final key = gridKey(_areaId!, c.templateId);
        final row = [..._row(grid, key)];
        row[c.day - 1] = v;
        if (sameCounts(row, _base(grid, key))) {
          _draft.remove(key);
        } else {
          _draft[key] = row;
        }
      }
    });
  }

  void _toggle(_Sel c) {
    HapticFeedback.selectionClick();
    setState(
        () => _selected.contains(c) ? _selected.remove(c) : _selected.add(c));
  }

  void _toggleGroup(Iterable<_Sel> cells) {
    HapticFeedback.selectionClick();
    setState(() {
      final all = cells.every(_selected.contains);
      if (all) {
        _selected.removeAll(cells);
      } else {
        _selected.addAll(cells);
      }
    });
  }

  Future<void> _save(Map<String, WeekCounts> grid,
      List<StaffingRequirementEntity> existing) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final vm = ref.read(staffingViewModelProvider.notifier);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      for (final entry in _draft.entries.toList()) {
        final parts = entry.key.split('|');
        final wanted = rulesForCounts(parts[0], parts[1], entry.value);
        final keep = {for (final r in wanted) r.requirementId};
        for (final old in existing.where(
            (r) => r.areaId == parts[0] && r.shiftTemplateId == parts[1])) {
          if (!keep.contains(old.requirementId)) {
            await vm.deleteRequirement(old.requirementId);
          }
        }
        for (final r in wanted) {
          await vm.saveRequirement(r);
        }
        _draft.remove(entry.key);
      }
      if (!mounted) return;
      final areaName = ref
          .read(staffingViewModelProvider)
          .areas
          .where((a) => a.areaId == _areaId)
          .map((a) => a.name)
          .firstOrNull;
      logAudit(ref.read(firebaseFirestoreProvider), 'save', 'staffing',
          areaName ?? '');
      setState(() => _saving = false);
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.plSaved)));
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.plSaveFailed;
        });
      }
    }
  }

  /// Adds the reception's shifts and numbers after the admin confirms.
  Future<void> _reception(
      List<ReceptionArea> areas,
      List<ShiftTemplateEntity> templates,
      List<StaffingRequirementEntity> existing) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final plan = planReception(areas, templates);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _ReceptionDialog(plan: plan),
    );
    if (ok != true || !mounted) return;
    final shifts = ref.read(shiftTemplatesProvider.notifier);
    final staffing = ref.read(staffingViewModelProvider.notifier);
    setState(() => _saving = true);
    try {
      final periodIds = <WorkPeriod, String>{
        for (final e in plan.periodTemplates.entries)
          if (e.value != null) e.key: e.value!.templateId,
      };
      for (final s in plan.shiftsToCreate) {
        final id = const Uuid().v4();
        final now = DateTime.now();
        await shifts.save(ShiftTemplateEntity(
          templateId: id,
          name: s.name,
          startMinute: s.startMinute,
          durationMinutes: s.durationMinutes,
          isNightShift: s.isNight,
          colorValue: s.colorValue,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ));
        for (final e in kPeriodShifts.entries) {
          if (identical(e.value, s)) periodIds[e.key] = id;
        }
      }
      for (final (area, need) in plan.places) {
        final wanted = [
          for (final p in WorkPeriod.values)
            ...rulesForCounts(
                area.areaId, periodIds[p]!, List.filled(7, need.countFor(p))),
        ];
        final keep = {for (final r in wanted) r.requirementId};
        for (final old in existing.where((r) => r.areaId == area.areaId)) {
          if (!keep.contains(old.requirementId)) {
            await staffing.deleteRequirement(old.requirementId);
          }
        }
        for (final r in wanted) {
          await staffing.saveRequirement(r);
        }
      }
      logAudit(ref.read(firebaseFirestoreProvider), 'save', 'staffing',
          l10n.rpTitle);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _draft.clear();
        _selected.clear();
      });
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.rpDone)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showMaterialBanner(MaterialBanner(
        content: Text(l10n.rpFailed),
        actions: [
          TextButton(
            onPressed: messenger.hideCurrentMaterialBanner,
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ));
    }
  }

  void _suggest(Map<String, WeekCounts> grid, ReceptionArea area,
      List<ShiftTemplateEntity> templates) {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final cells = <_Sel, int>{};
    for (final t in templates) {
      final n = packHeadcountFor(area.name, t.name);
      if (n <= 0) continue;
      final row = _row(grid, gridKey(area.areaId, t.templateId));
      for (var d = 1; d <= 7; d++) {
        if (row[d - 1] == 0) cells[(templateId: t.templateId, day: d)] = n;
      }
    }
    messenger.clearSnackBars();
    if (cells.isEmpty) {
      messenger.showTop(SnackBar(content: Text(l10n.plSuggestNone)));
      return;
    }
    cells.forEach((c, n) => _setCells(grid, [c], n));
    messenger.showTop(SnackBar(content: Text(l10n.plSuggested(cells.length))));
  }

  Future<void> _patterns(Map<String, WeekCounts> grid, ReceptionArea area,
      List<ShiftTemplateEntity> templates) async {
    final result = await showDialog<_PatternResult>(
      context: context,
      builder: (_) => const _PatternDialog(),
    );
    if (result == null || !mounted) return;
    for (final t in templates) {
      final row = _row(grid, gridKey(area.areaId, t.templateId));
      for (final d in result.days) {
        final v = result.copyFrom != null
            ? row[result.copyFrom! - 1]
            : row[d - 1] + result.delta;
        _setCells(grid, [(templateId: t.templateId, day: d)], v);
      }
    }
  }

  Future<void> _saved(Map<String, WeekCounts> grid, ReceptionArea area,
      List<ShiftTemplateEntity> templates) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final action = await showDialog<_SavedAction>(
      context: context,
      builder: (_) => const _SavedPatternsDialog(),
    );
    if (action == null || !mounted) return;
    if (action.apply case final p?) {
      setState(() {
        for (final t in templates) {
          final copy = [...(p.rows[t.templateId] ?? List.filled(7, 0))];
          final key = gridKey(area.areaId, t.templateId);
          if (sameCounts(copy, _base(grid, key))) {
            _draft.remove(key);
          } else {
            _draft[key] = copy;
          }
        }
      });
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.spApplied(p.name))));
      return;
    }
    final name = action.saveAs!;
    try {
      await ref.read(staffingPatternsRepositoryProvider).save(
            name,
            {
              for (final t in templates)
                t.templateId: _row(grid, gridKey(area.areaId, t.templateId))
            },
            ref.read(staffingPatternsProvider).valueOrNull ?? const [],
          );
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.spSaved(name))));
    } catch (_) {
      messenger
        ..clearSnackBars()
        ..showTop(SnackBar(content: Text(l10n.plSaveFailed)));
    }
  }

  Future<void> _copyFrom(Map<String, WeekCounts> grid, ReceptionArea target,
      List<ReceptionArea> others, List<ShiftTemplateEntity> templates) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final source = await showDialog<ReceptionArea>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.plCopyTitle),
        children: [
          for (final a in others)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, a),
              child: Text(a.name),
            ),
        ],
      ),
    );
    if (source == null || !mounted) return;
    setState(() {
      for (final t in templates) {
        final copy = [..._row(grid, gridKey(source.areaId, t.templateId))];
        final key = gridKey(target.areaId, t.templateId);
        if (sameCounts(copy, _base(grid, key))) {
          _draft.remove(key);
        } else {
          _draft[key] = copy;
        }
      }
    });
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(content: Text(l10n.plCopied)));
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(staffingViewModelProvider);
    final templatesAll = ref.watch(shiftTemplatesProvider).valueOrNull ??
        const <ShiftTemplateEntity>[];
    final employees =
        ref.watch(employeesViewModelProvider).valueOrNull ?? const [];
    final areas = state.areas.where((a) => a.isActive).toList();
    // Numbers are set on the plain shift of each part of the day; longer
    // shifts (8-10, 8pm-10am) are only what people work, so they are hidden
    // here unless an older rule still uses them.
    final live = templatesAll.where((t) => t.isActive).toList();
    final ruled = {for (final r in state.requirements) r.shiftTemplateId};
    final plain =
        live.where((t) => isPeriodShift(t) || ruled.contains(t.templateId));
    final templates = (plain.isEmpty ? live : plain.toList())
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    final ready = areas.isNotEmpty && templates.isNotEmpty;

    if (_areaId == null || !areas.any((a) => a.areaId == _areaId)) {
      _areaId = areas.firstOrNull?.areaId;
    }
    final area = areas.where((a) => a.areaId == _areaId).firstOrNull;
    final grid = gridFromRules(state.requirements);
    // What the planner shows: saved rules with the unsaved edits on top.
    final effective = {...grid, ..._draft};
    final dirty = _dirtyCells(grid);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.staffingTitle),
        actions: [
          if (MediaQuery.sizeOf(context).width < 600)
            IconButton(
              tooltip: l10n.rpButton,
              icon: const Icon(Icons.auto_awesome_outlined),
              onPressed: state.isLoading
                  ? null
                  : () => _reception(areas, templatesAll, state.requirements),
            )
          else
            TextButton.icon(
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text(l10n.rpButton),
              onPressed: state.isLoading
                  ? null
                  : () => _reception(areas, templatesAll, state.requirements),
            ),
          const PageHelpButton(),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomNavigationBar: ready
          ? _BottomBar(
              selected: _selected,
              grid: grid,
              areaId: area?.areaId,
              row: _row,
              dirty: dirty,
              saving: _saving,
              error: _error,
              onSet: (v) => _setCells(grid, _selected.toList(), v),
              onClear: () => setState(_selected.clear),
              onSave: () => _save(grid, state.requirements),
              onDiscard: () => setState(() {
                _draft.clear();
                _error = null;
              }),
            )
          : null,
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? AppErrorView(
                  error: state.error!,
                  page: 'staffing',
                  onRetry: () => ref.invalidate(staffingViewModelProvider),
                )
              : PageContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!ready)
                        InfoBanner(
                          tone: Tone.warning,
                          message: l10n.stNeedAreasShifts,
                          actionLabel: areas.isEmpty
                              ? l10n.stNeedAreasAction
                              : l10n.stNeedShiftsAction,
                          onAction: () => context.go(
                              areas.isEmpty ? '/admin/areas' : '/admin/shifts'),
                        )
                      else ...[
                        _Summary(
                          effective: effective,
                          areas: areas,
                          templates: templates,
                          teamHours: employees
                              .where((e) => e.isActive)
                              .fold<double>(0, (s, e) => s + e.maxWeeklyHours),
                          hasTeam: employees.any((e) => e.isActive),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _areaBar(l10n, areas, effective),
                        const SizedBox(height: AppSpacing.md),
                        if (area != null) ...[
                          _tools(l10n, grid, area, areas, templates),
                          const SizedBox(height: AppSpacing.md),
                          _PlannerGrid(
                            area: area,
                            templates: templates,
                            row: (t) => _row(grid, gridKey(area.areaId, t)),
                            base: (t) => _base(grid, gridKey(area.areaId, t)),
                            selected: _selected,
                            onTap: _toggle,
                            onGroup: _toggleGroup,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        _broken(l10n, state, templates),
                      ],
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
    );
  }

  Widget _areaBar(AppLocalizations l10n, List<ReceptionArea> areas,
      Map<String, WeekCounts> effective) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final a in areas)
          ChoiceChip(
            label: Text(
                l10n.plAreaTotal(a.name, weeklySlots(effective, {a.areaId}))),
            selected: a.areaId == _areaId,
            onSelected: (_) => setState(() {
              _areaId = a.areaId;
              _selected.clear();
            }),
          ),
      ],
    );
  }

  Widget _tools(
      AppLocalizations l10n,
      Map<String, WeekCounts> grid,
      ReceptionArea area,
      List<ReceptionArea> areas,
      List<ShiftTemplateEntity> templates) {
    final theme = Theme.of(context);
    final others = areas.where((a) => a.areaId != area.areaId).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.plHint,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.select_all, size: 18),
              label: Text(l10n.plSelectAll),
              onPressed: () => setState(() {
                _selected
                  ..clear()
                  ..addAll([
                    for (final t in templates)
                      for (var d = 1; d <= 7; d++)
                        (templateId: t.templateId, day: d)
                  ]);
              }),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.auto_fix_high, size: 18),
              label: Text(l10n.plSuggest),
              onPressed: () => _suggest(grid, area, templates),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
              label: Text(l10n.ptTitle),
              onPressed: () => _patterns(grid, area, templates),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.bookmarks_outlined, size: 18),
              label: Text(l10n.spTitle),
              onPressed: () => _saved(grid, area, templates),
            ),
            if (others.isNotEmpty)
              OutlinedButton.icon(
                icon: const Icon(Icons.copy_all_outlined, size: 18),
                label: Text(l10n.plCopyFrom),
                onPressed: () => _copyFrom(grid, area, others, templates),
              ),
          ],
        ),
      ],
    );
  }

  Widget _broken(AppLocalizations l10n, StaffingState state,
      List<ShiftTemplateEntity> templates) {
    final allAreaIds = {for (final a in state.areas) a.areaId};
    final tIds = {for (final t in templates) t.templateId};
    final bad = state.requirements
        .where((r) =>
            !allAreaIds.contains(r.areaId) || !tIds.contains(r.shiftTemplateId))
        .toList();
    if (bad.isEmpty) return const SizedBox.shrink();
    final vm = ref.read(staffingViewModelProvider.notifier);
    return SectionCard(
      title: l10n.plBrokenTitle,
      icon: Icons.build_circle_outlined,
      child: Column(children: [
        for (final r in bad)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.warning_amber_rounded),
            title: Text(
                '${r.requiredCount} · ${r.dayOfWeek == 0 ? l10n.everyDay : localizedDayName(l10n, r.dayOfWeek)}'),
            subtitle: Text(l10n.stBrokenRule),
            trailing: IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => vm.deleteRequirement(r.requirementId),
            ),
          ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- summary

class _Summary extends StatelessWidget {
  final Map<String, WeekCounts> effective;
  final List<ReceptionArea> areas;
  final List<ShiftTemplateEntity> templates;
  final double teamHours;
  final bool hasTeam;

  const _Summary({
    required this.effective,
    required this.areas,
    required this.templates,
    required this.teamHours,
    required this.hasTeam,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final demand = weeklyDemandHours(
        effective,
        {for (final t in templates) t.templateId: t},
        {for (final a in areas) a.areaId});
    final slots = weeklySlots(effective, {for (final a in areas) a.areaId});
    final short = hasTeam && demand > teamHours;
    final ratio = teamHours <= 0 ? 0.0 : (demand / teamHours).clamp(0.0, 1.0);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.sm,
            children: [
              _Stat(label: l10n.plDemand, value: l10n.plHours(_hours(demand))),
              _Stat(
                  label: l10n.plCapacity,
                  value: hasTeam ? l10n.plHours(_hours(teamHours)) : '—'),
              _Stat(label: '', value: l10n.plSlots(slots), small: true),
            ],
          ),
          if (hasTeam) ...[
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: ratio,
                color:
                    short ? theme.colorScheme.error : theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.surfaceContainerHigh,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: StatusPill(
              label: !hasTeam
                  ? l10n.plCapNoTeam
                  : short
                      ? l10n.plCapShort(_hours(demand - teamHours))
                      : l10n.plCapOk,
              tone: !hasTeam
                  ? Tone.neutral
                  : short
                      ? Tone.warning
                      : Tone.success,
              icon: short
                  ? Icons.warning_amber_rounded
                  : Icons.check_circle_outline,
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final bool small;
  const _Stat({required this.label, required this.value, this.small = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.isNotEmpty)
          Text(label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Text(value,
            style: small
                ? theme.textTheme.bodyMedium
                : theme.textTheme.headlineSmall),
      ],
    );
  }
}

// ------------------------------------------------------------------- grid

class _PlannerGrid extends StatelessWidget {
  final ReceptionArea area;
  final List<ShiftTemplateEntity> templates;
  final WeekCounts Function(String templateId) row;
  final WeekCounts Function(String templateId) base;
  final Set<_Sel> selected;
  final void Function(_Sel) onTap;
  final void Function(Iterable<_Sel>) onGroup;

  const _PlannerGrid({
    required this.area,
    required this.templates,
    required this.row,
    required this.base,
    required this.selected,
    required this.onTap,
    required this.onGroup,
  });

  static const double _cellH = 52;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final days = DateTimeUtils.daysOfWeek();

    Widget cell(ShiftTemplateEntity t, int d) {
      final r = row(t.templateId);
      final b = base(t.templateId);
      final sel = (templateId: t.templateId, day: d);
      return Expanded(
        child: _Cell(
          value: r[d - 1],
          changed: r[d - 1] != b[d - 1],
          selected: selected.contains(sel),
          height: _cellH,
          label: l10n.plCellLabel(
              area.name, t.name, localizedDayName(l10n, d), r[d - 1]),
          onTap: () => onTap(sel),
        ),
      );
    }

    Widget header(String text,
        {String? sub, VoidCallback? onTap, bool center = false}) {
      return InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(text,
                      maxLines: 1, style: theme.textTheme.labelLarge),
                ),
                if (sub != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(sub,
                        maxLines: 1,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    List<_Sel> dayCells(int d) =>
        [for (final t in templates) (templateId: t.templateId, day: d)];
    List<_Sel> shiftCells(ShiftTemplateEntity t) =>
        [for (final d in days) (templateId: t.templateId, day: d)];

    // Wide: shifts down the side, days across. Narrow (phone): days down the
    // side and shifts across, so seven columns never get crushed.
    final rows = <Widget>[];
    const gap = SizedBox(height: 6);
    if (wide) {
      rows.add(Row(children: [
        const SizedBox(width: 150),
        for (final d in days)
          Expanded(
              child: header(localizedDayName(l10n, d),
                  center: true, onTap: () => onGroup(dayCells(d)))),
        SizedBox(
            width: 56,
            child: Center(
                child: Text(l10n.plTotal, style: theme.textTheme.labelMedium))),
      ]));
      for (final t in templates) {
        rows.add(gap);
        final total = row(t.templateId).fold<int>(0, (s, c) => s + c);
        rows.add(Row(children: [
          SizedBox(
              width: 150,
              child: header(t.name,
                  sub: _window(t), onTap: () => onGroup(shiftCells(t)))),
          for (final d in days) cell(t, d),
          SizedBox(
              width: 56,
              child: Center(
                  child: Text('$total', style: theme.textTheme.titleMedium))),
        ]));
      }
    } else {
      rows.add(Row(children: [
        const SizedBox(width: 84),
        for (final t in templates)
          Expanded(
              child: header(t.name,
                  sub: _window(t),
                  center: true,
                  onTap: () => onGroup(shiftCells(t)))),
      ]));
      for (final d in days) {
        rows.add(gap);
        rows.add(Row(children: [
          SizedBox(
              width: 84,
              child: header(localizedDayName(l10n, d),
                  onTap: () => onGroup(dayCells(d)))),
          for (final t in templates) cell(t, d),
        ]));
      }
    }

    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(children: rows),
    );
  }
}

class _Cell extends StatelessWidget {
  final int value;
  final bool changed;
  final bool selected;
  final double height;
  final String label;
  final VoidCallback onTap;

  const _Cell({
    required this.value,
    required this.changed,
    required this.selected,
    required this.height,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    // Intensity grows with the headcount; the number itself is always shown,
    // so colour is never the only signal.
    final tint = value == 0
        ? c.surfaceContainerLow
        : Color.alphaBlend(
            c.primary.withValues(alpha: 0.10 + 0.07 * value.clamp(1, 6)),
            c.surface);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: selected ? c.primaryContainer : tint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(
                color: selected ? c.primary : c.outlineVariant,
                width: selected ? 2 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: onTap,
            child: SizedBox(
              height: height,
              child: Stack(alignment: Alignment.center, children: [
                Text(value == 0 ? '–' : '$value',
                    style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight:
                            value == 0 ? FontWeight.w400 : FontWeight.w700,
                        color: value == 0
                            ? c.onSurfaceVariant
                            : (selected ? c.onPrimaryContainer : c.onSurface))),
                if (changed)
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: Icon(Icons.circle, size: 8, color: c.tertiary),
                  ),
                if (selected)
                  PositionedDirectional(
                    bottom: 3,
                    end: 4,
                    child: Icon(Icons.check_circle, size: 14, color: c.primary),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- bottom bar

class _BottomBar extends StatelessWidget {
  final Set<_Sel> selected;
  final Map<String, WeekCounts> grid;
  final String? areaId;
  final WeekCounts Function(Map<String, WeekCounts>, String) row;
  final int dirty;
  final bool saving;
  final String? error;
  final ValueChanged<int> onSet;
  final VoidCallback onClear;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  const _BottomBar({
    required this.selected,
    required this.grid,
    required this.areaId,
    required this.row,
    required this.dirty,
    required this.saving,
    required this.error,
    required this.onSet,
    required this.onClear,
    required this.onSave,
    required this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    if (selected.isEmpty && dirty == 0 && error == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    int? common;
    var mixed = false;
    for (final s in selected) {
      final v = row(grid, gridKey(areaId ?? '', s.templateId))[s.day - 1];
      if (common == null) {
        common = v;
      } else if (common != v) {
        mixed = true;
      }
    }
    final current = mixed ? null : common;

    return Material(
      elevation: 8,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (selected.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: Text(l10n.plSelected(selected.length),
                          style: theme.textTheme.labelLarge),
                    ),
                    IconButton.filledTonal(
                      tooltip: '−',
                      icon: const Icon(Icons.remove),
                      onPressed: (current ?? 1) > 0
                          ? () => onSet((current ?? 1) - 1)
                          : null,
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(mixed ? l10n.plMixed : '${current ?? 0}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge),
                    ),
                    IconButton.filledTonal(
                      tooltip: '+',
                      icon: const Icon(Icons.add),
                      onPressed: (current ?? 0) < kMaxHeadcount
                          ? () => onSet((current ?? 0) + 1)
                          : null,
                    ),
                    for (final n in const [0, 1, 2, 3, 4, 5])
                      ChoiceChip(
                        label: Text('$n'),
                        selected: current == n,
                        onSelected: (_) => onSet(n),
                      ),
                    TextButton(
                        onPressed: onClear, child: Text(l10n.plClearSelection)),
                  ],
                ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(error!,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.error)),
              ],
              if (dirty > 0) ...[
                if (selected.isNotEmpty) const Divider(height: AppSpacing.md),
                Row(children: [
                  Expanded(
                      child: Text(l10n.plUnsaved(dirty),
                          style: theme.textTheme.bodyMedium)),
                  TextButton(
                      onPressed: saving ? null : onDiscard,
                      child: Text(l10n.plDiscard)),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    onPressed: saving ? null : onSave,
                    child: Text(saving ? l10n.fxSaving : l10n.plSaveChanges),
                  ),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- patterns

class _PatternResult {
  final int? copyFrom; // null => adjust mode
  final Set<int> days;
  final int delta;
  const _PatternResult.copy(int from, this.days)
      : copyFrom = from,
        delta = 0;
  const _PatternResult.adjust(this.days, this.delta) : copyFrom = null;
}

class _PatternDialog extends StatefulWidget {
  const _PatternDialog();

  @override
  State<_PatternDialog> createState() => _PatternDialogState();
}

class _PatternDialogState extends State<_PatternDialog> {
  int _from = 1;
  final _copyTo = <int>{};
  final _adjustDays = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Widget chips(Set<int> set, {int? exclude}) => Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final d in DateTimeUtils.daysOfWeek())
              if (d != exclude)
                FilterChip(
                  label: Text(localizedDayName(l10n, d)),
                  selected: set.contains(d),
                  onSelected: (v) =>
                      setState(() => v ? set.add(d) : set.remove(d)),
                ),
          ],
        );

    return AlertDialog(
      title: Text(l10n.ptTitle),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.ptApplyHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.ptCopyDay, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<int>(
                key: ValueKey<Object?>(_from),
                initialValue: _from,
                decoration: InputDecoration(labelText: l10n.ptFrom),
                items: [
                  for (final d in DateTimeUtils.daysOfWeek())
                    DropdownMenuItem(
                        value: d, child: Text(localizedDayName(l10n, d)))
                ],
                onChanged: (v) => setState(() {
                  _from = v ?? 1;
                  _copyTo.remove(_from);
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.ptTo, style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ActionChip(
                      label: Text(l10n.ptAllOthers),
                      onPressed: () => setState(() => _copyTo
                        ..clear()
                        ..addAll([
                          for (final d in DateTimeUtils.daysOfWeek())
                            if (d != _from) d
                        ])),
                    ),
                  ]),
              const SizedBox(height: AppSpacing.sm),
              chips(_copyTo, exclude: _from),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonal(
                  onPressed: _copyTo.isEmpty
                      ? null
                      : () => Navigator.pop(
                          context, _PatternResult.copy(_from, {..._copyTo})),
                  child: Text(l10n.ptApply),
                ),
              ),
              const Divider(height: AppSpacing.xl),
              Text(l10n.ptAdjust, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              chips(_adjustDays),
              const SizedBox(height: AppSpacing.sm),
              Wrap(spacing: AppSpacing.sm, children: [
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.remove),
                  label: Text(l10n.ptLower),
                  onPressed: _adjustDays.isEmpty
                      ? null
                      : () => Navigator.pop(
                          context, _PatternResult.adjust({..._adjustDays}, -1)),
                ),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.add),
                  label: Text(l10n.ptRaise),
                  onPressed: _adjustDays.isEmpty
                      ? null
                      : () => Navigator.pop(
                          context, _PatternResult.adjust({..._adjustDays}, 1)),
                ),
              ]),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
      ],
    );
  }
}

// ---------------------------------------------------------- saved patterns

/// Either a pattern to apply, or a name to save the open area's week under.
class _SavedAction {
  final StaffingPattern? apply;
  final String? saveAs;
  const _SavedAction.apply(StaffingPattern this.apply) : saveAs = null;
  const _SavedAction.save(String this.saveAs) : apply = null;
}

class _SavedPatternsDialog extends ConsumerStatefulWidget {
  const _SavedPatternsDialog();

  @override
  ConsumerState<_SavedPatternsDialog> createState() =>
      _SavedPatternsDialogState();
}

class _SavedPatternsDialogState extends ConsumerState<_SavedPatternsDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final patterns = ref.watch(staffingPatternsProvider);
    final name = _name.text.trim();
    final replaces = (patterns.valueOrNull ?? const [])
        .any((p) => p.name.trim().toLowerCase() == name.toLowerCase());

    return AlertDialog(
      title: Text(l10n.spTitle),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.spHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _name,
                maxLength: 40,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.spName,
                  helperText:
                      name.isNotEmpty && replaces ? l10n.spReplaces : null,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) {
                  if (name.isNotEmpty) {
                    Navigator.pop(context, _SavedAction.save(name));
                  }
                },
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: Text(l10n.spSave),
                  onPressed: name.isEmpty
                      ? null
                      : () => Navigator.pop(context, _SavedAction.save(name)),
                ),
              ),
              const Divider(height: AppSpacing.xl),
              patterns.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => AppErrorView(
                  error: e,
                  stack: st,
                  page: 'staffing-patterns',
                  compact: true,
                  onRetry: () => ref.invalidate(staffingPatternsProvider),
                ),
                data: (list) => list.isEmpty
                    ? Text(l10n.spEmpty, style: theme.textTheme.bodyMedium)
                    : Column(children: [
                        for (final p in list)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.bookmark_outline),
                            title: Text(p.name),
                            subtitle: Text(l10n.spSlots(p.weeklySlots)),
                            onTap: () =>
                                Navigator.pop(context, _SavedAction.apply(p)),
                            trailing: IconButton(
                              tooltip: l10n.spDelete(p.name),
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => ref
                                  .read(staffingPatternsRepositoryProvider)
                                  .delete(p.id),
                            ),
                          ),
                      ]),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
      ],
    );
  }
}

/// Shows what "set up reception" will add before anything is written.
class _ReceptionDialog extends StatelessWidget {
  final ReceptionPlan plan;
  const _ReceptionDialog({required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Widget title(String t) => Padding(
          padding:
              const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
          child: Text(t,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.primary)),
        );
    String clock(int m) {
      final x = m % 1440;
      return '${(x ~/ 60).toString().padLeft(2, '0')}:${(x % 60).toString().padLeft(2, '0')}';
    }

    return AlertDialog(
      title: Text(l10n.rpTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.rpIntro),
              title(l10n.rpShifts),
              if (plan.shiftsToCreate.isEmpty)
                Text(l10n.rpNoShifts)
              else
                for (final sh in plan.shiftsToCreate)
                  Text(
                      '• ${sh.name}   ${clock(sh.startMinute)} – ${clock(sh.startMinute + sh.durationMinutes)}'),
              title(l10n.rpPlaces),
              for (final (area, need) in plan.places)
                Text(
                    '• ${l10n.rpRow(area.name, need.morning, need.evening, need.night)}'),
              if (plan.missingPlaces.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(l10n.rpMissing(plan.missingPlaces.join('، ')),
                    style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(l10n.rpNote,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed:
              plan.places.isEmpty ? null : () => Navigator.pop(context, true),
          child: Text(l10n.rpApply),
        ),
      ],
    );
  }
}
