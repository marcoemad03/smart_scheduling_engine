import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/text_utils.dart';
import 'package:reception_workforce_scheduler/core/widgets/form_sheet.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/usage_checker.dart';
import 'package:reception_workforce_scheduler/features/shifts/data/shift_templates_repository.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/entities/shift_template.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

const _colors = [
  0xFF1E6FD9,
  0xFF2E8B57,
  0xFFC77700,
  0xFF8E44AD,
  0xFFC0392B,
  0xFF138D90,
  0xFF795548,
  0xFF546E7A,
];

String _clock(int minute) {
  final m = ((minute % 1440) + 1440) % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

String _hours(int minutes) {
  final h = minutes / 60;
  return h.toStringAsFixed(minutes % 60 == 0 ? 0 : 1);
}

bool _isOvernight(int start, int duration) => start + duration > 1440;

/// Shift templates: the reusable "08:00 to 16:00" building blocks used by
/// staffing rules and schedules.
class ShiftTemplatePage extends ConsumerWidget {
  const ShiftTemplatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(shiftTemplatesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shiftTemplatesTitle),
        actions: const [PageHelpButton(), SizedBox(width: AppSpacing.sm)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.addShift),
        onPressed: () => _openForm(context, null),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => AppErrorView(
          error: e,
          stack: st,
          page: 'shifts',
          onRetry: () => ref.invalidate(shiftTemplatesProvider),
        ),
        data: (templates) {
          if (templates.isEmpty) {
            return EmptyState(
              icon: Icons.schedule,
              title: l10n.noTemplatesYet,
              actionLabel: l10n.addShift,
              onAction: () => _openForm(context, null),
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
                itemCount: templates.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) =>
                    _TemplateTile(template: templates[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _openForm(BuildContext context, ShiftTemplateEntity? t) =>
    showFormSheet<void>(context, builder: (_) => _TemplateForm(template: t));

class _TemplateTile extends ConsumerWidget {
  final ShiftTemplateEntity template;
  const _TemplateTile({required this.template});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final t = template;
    final overnight = _isOvernight(t.startMinute, t.durationMinutes);
    final end = (t.startMinute + t.durationMinutes) % 1440;

    return Card(
      child: Opacity(
        opacity: t.isActive ? 1 : 0.65,
        child: ListTile(
          onTap: () => _openForm(context, t),
          leading: CircleAvatar(
            backgroundColor: Color(t.colorValue),
            child: Icon(
              overnight ? Icons.nightlight_round : Icons.wb_sunny_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          title: Text(t.name),
          subtitle: Text(
            '${_clock(t.startMinute)} → ${_clock(end)}'
            '${overnight ? ' ${l10n.plusOneDay}' : ''} · '
            '${l10n.fxHoursShort(_hours(t.durationMinutes))}',
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: '${l10n.active}: ${t.name}',
                child: Switch(
                  value: t.isActive,
                  onChanged: (v) => ref
                      .read(shiftTemplatesProvider.notifier)
                      .save(t.copyWith(isActive: v)),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: l10n.fxMoreActions,
                onSelected: (v) {
                  if (v == 'edit') _openForm(context, t);
                  if (v == 'delete') _delete(context, ref, t);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                          leading: const Icon(Icons.edit_outlined),
                          title: Text(l10n.edit))),
                  PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                          leading: Icon(Icons.delete_outline, color: c.error),
                          title: Text(l10n.delete))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, ShiftTemplateEntity t) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final vm = ref.read(shiftTemplatesProvider.notifier);
    final usage =
        await ref.read(usageCheckerProvider).forTemplate(t.templateId);
    if (!context.mounted) return;

    if (usage.inUse) {
      final deactivate = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.link),
          title: Text(l10n.fxTemplateUsedTitle(t.name)),
          content:
              Text(l10n.fxTemplateUsedBody(usage.staffingRules, usage.shifts)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel)),
            if (t.isActive)
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.fxDeactivateInstead)),
          ],
        ),
      );
      if (deactivate == true) await vm.save(t.copyWith(isActive: false));
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteTemplateTitle),
        content: Text(l10n.deleteTemplateBody(t.name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await vm.delete(t.templateId);
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(content: Text(l10n.fxDeleted(t.name))));
  }
}

class _Preset {
  final String Function(AppLocalizations) name;
  final int start;
  final int end;
  const _Preset(this.name, this.start, this.end);
}

final _presets = <_Preset>[
  _Preset((l) => l.fxPresetMorning, 7 * 60, 15 * 60),
  _Preset((l) => l.fxPresetEvening, 15 * 60, 23 * 60),
  _Preset((l) => l.fxPresetNight, 23 * 60, 7 * 60),
];

class _TemplateForm extends ConsumerStatefulWidget {
  final ShiftTemplateEntity? template;
  const _TemplateForm({this.template});

  @override
  ConsumerState<_TemplateForm> createState() => _TemplateFormState();
}

class _TemplateFormState extends ConsumerState<_TemplateForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late int _start;
  late int _end;
  late int _color;
  late bool _active;
  bool _saving = false;
  String? _error;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final t = widget.template;
    _name = TextEditingController(text: t?.name ?? '');
    _start = t?.startMinute ?? 8 * 60;
    _end = t == null ? 16 * 60 : (t.startMinute + t.durationMinutes) % 1440;
    _color = t?.colorValue ?? _colors.first;
    _active = t?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  int get _duration => ((_end - _start) % 1440 + 1440) % 1440;

  Future<void> _pick(bool isStart) async {
    final current = isStart ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      final m = picked.hour * 60 + picked.minute;
      if (isStart) {
        _start = m;
      } else {
        _end = m;
      }
      _timeError = null;
    });
  }

  String? _validateName(String? v, AppLocalizations l10n) {
    final name = (v ?? '').trim();
    if (name.isEmpty) return l10n.required;
    final templates = ref.read(shiftTemplatesProvider).valueOrNull ?? const [];
    final taken = templates.any((t) =>
        t.templateId != widget.template?.templateId &&
        normalizeName(t.name) == normalizeName(name));
    return taken ? l10n.fxNameTaken(name) : null;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final okName = _formKey.currentState!.validate();
    if (_duration == 0) {
      setState(() => _timeError = l10n.fxShiftSameTime);
      return;
    }
    if (!okName) return;
    final navigator = Navigator.of(context);
    final vm = ref.read(shiftTemplatesProvider.notifier);
    final old = widget.template;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await vm.save(ShiftTemplateEntity(
        templateId: old?.templateId ?? const Uuid().v4(),
        name: _name.text.trim(),
        startMinute: _start,
        durationMinutes: _duration,
        isNightShift: _isOvernight(_start, _duration) || _start >= 1260,
        colorValue: _color,
        isActive: _active,
        createdAt: old?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      ));
      if (mounted) navigator.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.fxSaveFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final overnight = _isOvernight(_start, _duration);

    return FormSheetContent(
      title: widget.template == null
          ? l10n.addShiftTemplate
          : l10n.editShiftTemplate,
      icon: Icons.schedule,
      actions: FormActions(
        saving: _saving,
        error: _error,
        onSave: _save,
        onCancel: () => Navigator.pop(context),
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.fxQuickStart, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final p in _presets)
                  ActionChip(
                    avatar: const Icon(Icons.bolt, size: 18),
                    label: Text(
                        '${p.name(l10n)} ${_clock(p.start)}–${_clock(p.end)}'),
                    onPressed: () => setState(() {
                      _start = p.start;
                      _end = p.end;
                      _timeError = null;
                      if (_name.text.trim().isEmpty) {
                        _name.text = p.name(l10n);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.templateName),
              validator: (v) => _validateName(v, l10n),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _TimeField(
                    label: l10n.startTime,
                    value: _clock(_start),
                    onTap: () => _pick(true),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _TimeField(
                    label: l10n.fxEndTime,
                    value: _clock(_end),
                    onTap: () => _pick(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_timeError != null)
              Text(_timeError!,
                  style: theme.textTheme.bodySmall?.copyWith(color: c.error))
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusPill(
                      label: l10n.fxHoursShort(_hours(_duration)),
                      tone: Tone.info,
                      icon: Icons.timelapse),
                  if (overnight)
                    StatusPill(
                        label: l10n.overnightShift,
                        tone: Tone.warning,
                        icon: Icons.nightlight_round),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.color, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final col in _colors)
                  Semantics(
                    button: true,
                    selected: _color == col,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _color = col),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(col),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: _color == col
                                  ? c.onSurface
                                  : Colors.transparent,
                              width: 3),
                        ),
                        child: _color == col
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.colActive),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _TimeField(
      {required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
            labelText: label, suffixIcon: const Icon(Icons.access_time)),
        child: Text(value, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
