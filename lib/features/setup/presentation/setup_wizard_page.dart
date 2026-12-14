import 'package:reception_workforce_scheduler/core/l10n/durations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/text_utils.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/setup/data/setup_service.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/employee_import.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/starter_pack.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

typedef _Key = ({String areaId, String templateId});

/// Guided first-time setup: areas → shifts → headcount → team → build.
/// Each step saves on "continue" and is safe to run again (never duplicates).
class SetupWizardPage extends ConsumerStatefulWidget {
  const SetupWizardPage({super.key});

  @override
  ConsumerState<SetupWizardPage> createState() => _SetupWizardPageState();
}

class _SetupWizardPageState extends ConsumerState<SetupWizardPage> {
  static const _steps = 5;
  int _step = 0;
  bool _busy = false;
  String? _message;

  // Step 1 / 2
  final _pickedAreas = <String>{};
  final _pickedShifts = <String>{};
  final _customAreas = <String>[];
  final _areaCtrl = TextEditingController();
  List<({String id, String name})> _existingAreas = [];
  List<({String id, String name, int duration})> _existingShifts = [];

  // Step 3
  final _counts = <_Key, int>{};

  // Step 4
  final _pasteCtrl = TextEditingController();
  List<ImportRow> _rows = const [];
  int _imported = 0;

  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  @override
  void dispose() {
    _areaCtrl.dispose();
    _pasteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final svc = ref.read(setupServiceProvider);
    final a = await svc.loadAreas();
    final s = await svc.loadShifts();
    if (!mounted) return;
    setState(() {
      _existingAreas = a;
      _existingShifts = s;
      final haveAreas = {for (final e in a) normalizeName(e.name)};
      final haveShifts = {for (final e in s) normalizeName(e.name)};
      if (a.isEmpty) {
        _pickedAreas.addAll(hospitalAreas.map((e) => e.key));
      }
      if (s.isEmpty) {
        _pickedShifts.addAll(hospitalShifts.map((e) => e.key));
      }
      // Never offer something that already exists.
      _pickedAreas.removeWhere((k) => hospitalAreas.any((p) =>
          p.key == k &&
          (haveAreas.contains(normalizeName(p.nameEn)) ||
              haveAreas.contains(normalizeName(p.nameAr)))));
      _pickedShifts.removeWhere((k) => hospitalShifts.any((p) =>
          p.key == k &&
          (haveShifts.contains(normalizeName(p.nameEn)) ||
              haveShifts.contains(normalizeName(p.nameAr)))));
    });
  }

  bool _areaExists(PackArea p) {
    final have = {for (final e in _existingAreas) normalizeName(e.name)};
    return have.contains(normalizeName(p.nameEn)) ||
        have.contains(normalizeName(p.nameAr));
  }

  bool _shiftExists(PackShift p) {
    final have = {for (final e in _existingShifts) normalizeName(e.name)};
    return have.contains(normalizeName(p.nameEn)) ||
        have.contains(normalizeName(p.nameAr));
  }

  void _addCustom() {
    final parts = _areaCtrl.text
        .split(RegExp(r'[,،\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    setState(() {
      for (final p in parts) {
        final n = normalizeName(p);
        final dup = _customAreas.any((c) => normalizeName(c) == n) ||
            _existingAreas.any((c) => normalizeName(c.name) == n);
        if (!dup) _customAreas.add(p);
      }
      _areaCtrl.clear();
    });
  }

  Future<void> _prepareHeadcount() async {
    final svc = ref.read(setupServiceProvider);
    final areas = await svc.loadAreas();
    final shifts = await svc.loadShifts();
    final saved = await svc.loadEveryDayHeadcount();
    _existingAreas = areas;
    _existingShifts = shifts;
    _counts.clear();
    for (final a in areas) {
      for (final s in shifts) {
        final k = (areaId: a.id, templateId: s.id);
        _counts[k] =
            saved[k] ?? (saved.isEmpty ? packHeadcountFor(a.name, s.name) : 0);
      }
    }
  }

  Future<void> _run(Future<void> Function() work) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await work();
    } catch (_) {
      if (mounted) setState(() => _message = l10n.fxSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _next() async {
    final l10n = AppLocalizations.of(context)!;
    final svc = ref.read(setupServiceProvider);
    final ar = _ar;
    switch (_step) {
      case 0:
        await _run(() async {
          final list = <({String name, String? icon})>[
            for (final p in hospitalAreas)
              if (_pickedAreas.contains(p.key) && !_areaExists(p))
                (name: p.name(ar), icon: p.icon),
            for (final c in _customAreas) (name: c, icon: null),
          ];
          await svc.addAreas(list);
          await _loadExisting();
          if (_existingAreas.isEmpty) {
            setState(() => _message = l10n.suNeedAreas);
            return;
          }
          setState(() => _step = 1);
        });
      case 1:
        await _run(() async {
          await svc.addShifts([
            for (final p in hospitalShifts)
              if (_pickedShifts.contains(p.key) && !_shiftExists(p))
                (
                  name: p.name(ar),
                  start: p.startMinute,
                  duration: p.durationMinutes,
                  color: p.colorValue
                ),
          ]);
          await _loadExisting();
          if (_existingShifts.isEmpty) {
            setState(() => _message = l10n.suNeedShifts);
            return;
          }
          await _prepareHeadcount();
          setState(() => _step = 2);
        });
      case 2:
        await _run(() async {
          await svc.saveEveryDayHeadcount(_counts);
          ref.invalidate(areaListViewModelProvider);
          setState(() => _step = 3);
        });
      case 3:
        await _run(() async {
          if (_rows.any((r) => r.ok)) {
            _imported = await svc.importEmployees(_rows);
            ref.invalidate(employeesViewModelProvider);
          }
          // The builder may have loaded this week before setup: start it
          // fresh so it opens with the new places, shifts and people (F6).
          ref.invalidate(schedulerViewModelProvider);
          setState(() => _step = 4);
        });
    }
  }

  void _back() => setState(() {
        _message = null;
        _step = (_step - 1).clamp(0, _steps - 1);
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titles = [
      l10n.suStepAreas,
      l10n.suStepShifts,
      l10n.suStepHeadcount,
      l10n.suStepEmployees,
      l10n.suStepDone,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.suTitle),
        // Setup is reached from the dashboard; on a phone there is no side
        // menu to leave it, so always offer a way back (F5).
        leading: BackButton(onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/admin');
          }
        }),
      ),
      body: PageContainer(
        maxWidth: 820,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(titles[_step],
                    style: Theme.of(context).textTheme.headlineSmall),
                StatusPill(
                    label: l10n.suStepOf(_step + 1, _steps), tone: Tone.info),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                  minHeight: 8, value: (_step + 1) / _steps),
            ),
            const SizedBox(height: AppSpacing.lg),
            switch (_step) {
              0 => _areasStep(l10n),
              1 => _shiftsStep(l10n),
              2 => _headcountStep(l10n),
              3 => _teamStep(l10n),
              _ => _doneStep(l10n),
            },
            if (_message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Semantics(
                liveRegion: true,
                child: InfoBanner(tone: Tone.danger, message: _message!),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (_step < 4) _actions(l10n),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _actions(AppLocalizations l10n) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        if (_step > 0)
          OutlinedButton(
              onPressed: _busy ? null : _back, child: Text(l10n.suBack)),
        FilledButton(
          onPressed: _busy ? null : _next,
          child: _busy
              ? Text(l10n.fxSaving)
              : Text(_step == 3 && _rows.every((r) => !r.ok)
                  ? l10n.suSkip
                  : l10n.suNext),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- steps

  Widget _areasStep(AppLocalizations l10n) {
    return SectionCard(
      title: l10n.suStepAreas,
      subtitle: l10n.suAreasHint,
      icon: Icons.room_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            for (final p in hospitalAreas)
              FilterChip(
                label: Text(p.name(_ar)),
                selected: _pickedAreas.contains(p.key) || _areaExists(p),
                onSelected: _areaExists(p)
                    ? null
                    : (v) => setState(() => v
                        ? _pickedAreas.add(p.key)
                        : _pickedAreas.remove(p.key)),
              ),
            for (final c in _customAreas)
              InputChip(
                label: Text(c),
                selected: true,
                onDeleted: () => setState(() => _customAreas.remove(c)),
              ),
            for (final e in _existingAreas.where((e) => !hospitalAreas.any(
                (p) =>
                    normalizeName(p.nameEn) == normalizeName(e.name) ||
                    normalizeName(p.nameAr) == normalizeName(e.name))))
              Chip(
                avatar: const Icon(Icons.check, size: 16),
                label: Text(e.name),
              ),
          ]),
          const SizedBox(height: AppSpacing.md),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _areaCtrl,
                decoration: InputDecoration(hintText: l10n.suAddOwnHint),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCustom(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonal(
                onPressed: _addCustom, child: Text(l10n.suAddOwnAction)),
          ]),
          if (_existingAreas.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.suAlreadyThere,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }

  String _shiftLabel(PackShift p) {
    String f(int m) {
      final x = m % 1440;
      return '${(x ~/ 60).toString().padLeft(2, '0')}:${(x % 60).toString().padLeft(2, '0')}';
    }

    return '${p.name(_ar)} ${f(p.startMinute)}–${f(p.startMinute + p.durationMinutes)}';
  }

  Widget _shiftsStep(AppLocalizations l10n) {
    return SectionCard(
      title: l10n.suStepShifts,
      subtitle: l10n.suShiftsHint,
      icon: Icons.schedule,
      child: Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
        for (final p in hospitalShifts)
          FilterChip(
            label: Text(_shiftLabel(p)),
            selected: _pickedShifts.contains(p.key) || _shiftExists(p),
            onSelected: _shiftExists(p)
                ? null
                : (v) => setState(() =>
                    v ? _pickedShifts.add(p.key) : _pickedShifts.remove(p.key)),
          ),
        for (final e in _existingShifts.where((e) => !hospitalShifts.any((p) =>
            normalizeName(p.nameEn) == normalizeName(e.name) ||
            normalizeName(p.nameAr) == normalizeName(e.name))))
          Chip(avatar: const Icon(Icons.check, size: 16), label: Text(e.name)),
      ]),
    );
  }

  Widget _headcountStep(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return SectionCard(
      title: l10n.suStepHeadcount,
      subtitle: l10n.suHeadcountHint,
      icon: Icons.groups_outlined,
      child: Column(children: [
        for (final a in _existingAreas) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(a.name, style: theme.textTheme.titleSmall),
            ),
          ),
          for (final s in _existingShifts)
            _CountRow(
              label: s.name,
              value: _counts[(areaId: a.id, templateId: s.id)] ?? 0,
              onChanged: (v) =>
                  setState(() => _counts[(areaId: a.id, templateId: s.id)] = v),
            ),
          const Divider(),
        ],
      ]),
    );
  }

  Widget _teamStep(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final existing =
        ref.read(employeesViewModelProvider).valueOrNull ?? const [];
    final ok = _rows.where((r) => r.ok).length;
    String err(ImportError e) => switch (e) {
          ImportError.missingName => l10n.suErrMissingName,
          ImportError.badEmail => l10n.suErrBadEmail,
          ImportError.badHours => l10n.suErrBadHours,
          ImportError.duplicate => l10n.suErrDuplicate,
        };
    return SectionCard(
      title: l10n.suStepEmployees,
      subtitle: l10n.suEmployeesHint,
      icon: Icons.person_add_alt_1_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _pasteCtrl,
            minLines: 5,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(hintText: l10n.suPasteHint),
            onChanged: (v) => setState(
                () => _rows = parseEmployeeImport(v, existing: existing)),
          ),
          if (_rows.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text('${l10n.suPreview} · ${l10n.suImportN(ok)}',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            for (final r in _rows)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                    r.ok ? Icons.check_circle_outline : Icons.error_outline,
                    color: r.ok
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error),
                title: Text(
                    r.fullName.isEmpty ? l10n.suRowLine(r.line) : r.fullName),
                subtitle: Text([
                  if (r.phone.isNotEmpty) r.phone,
                  if (r.email.isNotEmpty) r.email,
                  formatHours(l10n, r.hours.round()),
                  for (final e in r.errors) err(e),
                  for (final _ in r.warnings) l10n.suWarnPhone,
                ].join(' · ')),
              ),
          ],
        ],
      ),
    );
  }

  Widget _doneStep(AppLocalizations l10n) {
    return SectionCard(
      title: l10n.suDoneTitle,
      icon: Icons.celebration_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.suDoneBody),
          if (_imported > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            StatusPill(
                label: l10n.suImported(_imported),
                tone: Tone.success,
                icon: Icons.check),
          ],
          const SizedBox(height: AppSpacing.lg),
          Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.sm, children: [
            FilledButton.icon(
              icon: const Icon(Icons.auto_awesome),
              label: Text(l10n.suGoBuilder),
              onPressed: () => context.go('/admin/builder'),
            ),
            OutlinedButton(
              onPressed: () => context.go('/admin'),
              child: Text(l10n.suGoDashboard),
            ),
          ]),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const _CountRow(
      {required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(label)),
      IconButton(
        tooltip: '−',
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: value > 0 ? () => onChanged(value - 1) : null,
      ),
      SizedBox(
        width: 32,
        child: Text('$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium),
      ),
      IconButton(
        tooltip: '+',
        icon: const Icon(Icons.add_circle_outline),
        onPressed: value < 50 ? () => onChanged(value + 1) : null,
      ),
    ]);
  }
}
