import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/text_utils.dart';
import 'package:reception_workforce_scheduler/core/widgets/form_sheet.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/usage_checker.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

const _iconChoices = <String, IconData>{
  'window': Icons.grid_view_outlined,
  'approvals': Icons.fact_check_outlined,
  'error': Icons.error_outline,
  'clinics': Icons.local_hospital_outlined,
  'operations': Icons.settings_outlined,
  'pharmacy': Icons.medication_outlined,
  'emergency': Icons.emergency_outlined,
  'reception': Icons.desk,
  'info': Icons.info_outline,
};

/// Work areas: where people can be scheduled. Order here is the order used on
/// every schedule screen, so it can be changed by dragging.
class AreaManagementPage extends ConsumerWidget {
  const AreaManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final areasAsync = ref.watch(areaListViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.areasTitle),
        actions: const [PageHelpButton(), SizedBox(width: AppSpacing.sm)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.addArea),
        onPressed: () => _openForm(context, ref, null),
      ),
      body: areasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, st) => AppErrorView(
          error: error,
          stack: st,
          page: 'areas',
          onRetry: () => ref.invalidate(areaListViewModelProvider),
        ),
        data: (areas) => areas.isEmpty
            ? EmptyState(
                icon: Icons.room_outlined,
                title: l10n.noAreasYet,
                message: l10n.addFirstArea,
                actionLabel: l10n.addArea,
                onAction: () => _openForm(context, ref, null),
              )
            : _AreaList(areas: areas),
      ),
    );
  }
}

Future<void> _openForm(
    BuildContext context, WidgetRef ref, ReceptionArea? area) {
  return showFormSheet<void>(
    context,
    builder: (_) => _AreaForm(area: area),
  );
}

class _AreaList extends ConsumerWidget {
  final List<ReceptionArea> areas;
  const _AreaList({required this.areas});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final actions = ref.read(areaActionsProvider);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              child: Row(
                children: [
                  Icon(Icons.swap_vert,
                      size: 18, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(l10n.fxAreaReorderHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 96),
                buildDefaultDragHandles: false,
                itemCount: areas.length,
                onReorder: (from, to) {
                  final ids = areas.map((a) => a.areaId).toList();
                  if (to > from) to -= 1;
                  ids.insert(to, ids.removeAt(from));
                  actions.reorderAreas(ids);
                },
                itemBuilder: (context, i) => _AreaTile(
                  key: ValueKey(areas[i].areaId),
                  area: areas[i],
                  index: i,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AreaTile extends ConsumerWidget {
  final ReceptionArea area;
  final int index;
  const _AreaTile({super.key, required this.area, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final icon = _iconChoices[area.icon];

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Opacity(
        opacity: area.isActive ? 1 : 0.65,
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.only(
              start: AppSpacing.sm, end: AppSpacing.sm),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Icon(Icons.drag_indicator, color: c.onSurfaceVariant),
                ),
              ),
              CircleAvatar(
                backgroundColor: c.primaryContainer,
                child: icon != null
                    ? Icon(icon, color: c.onPrimaryContainer)
                    : Text(
                        area.name.isEmpty
                            ? '?'
                            : area.name.characters.first.toUpperCase(),
                        style: TextStyle(color: c.onPrimaryContainer)),
              ),
            ],
          ),
          title: Text(area.name),
          subtitle: Text(
            area.description.isEmpty ? l10n.noDescription : area.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!area.isActive)
                StatusPill(label: l10n.inactive, tone: Tone.neutral),
              Semantics(
                label: '${l10n.active}: ${area.name}',
                child: Switch(
                  value: area.isActive,
                  onChanged: (v) => ref
                      .read(areaActionsProvider)
                      .updateArea(area.copyWith(isActive: v)),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: l10n.fxMoreActions,
                onSelected: (v) {
                  if (v == 'edit') _openForm(context, ref, area);
                  if (v == 'delete') _delete(context, ref, area);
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
      BuildContext context, WidgetRef ref, ReceptionArea area) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(areaActionsProvider);
    final usage = await ref.read(usageCheckerProvider).forArea(area.areaId);
    if (!context.mounted) return;

    if (usage.inUse) {
      final deactivate = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.link),
          title: Text(l10n.fxAreaUsedTitle(area.name)),
          content: Text(l10n.fxAreaUsedBody(
              usage.staffingRules, usage.employees, usage.shifts)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel)),
            if (area.isActive)
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.fxDeactivateInstead)),
          ],
        ),
      );
      if (deactivate == true) {
        await actions.updateArea(area.copyWith(isActive: false));
      }
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAreaTitle),
        content: Text(l10n.deleteAreaConfirm(area.name)),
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
    await actions.deleteArea(area.areaId);
    messenger
      ..clearSnackBars()
      ..showTop(SnackBar(content: Text(l10n.fxDeleted(area.name))));
  }
}

class _AreaForm extends ConsumerStatefulWidget {
  final ReceptionArea? area;
  const _AreaForm({this.area});

  @override
  ConsumerState<_AreaForm> createState() => _AreaFormState();
}

class _AreaFormState extends ConsumerState<_AreaForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  String? _icon;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.area?.name ?? '');
    _desc = TextEditingController(text: widget.area?.description ?? '');
    _icon = widget.area?.icon;
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  String? _validateName(String? v, AppLocalizations l10n) {
    final name = (v ?? '').trim();
    if (name.isEmpty) return l10n.required;
    final taken = (ref.read(areaListViewModelProvider).valueOrNull ?? const [])
        .any((a) =>
            a.areaId != widget.area?.areaId &&
            normalizeName(a.name) == normalizeName(name));
    return taken ? l10n.fxNameTaken(name) : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final actions = ref.read(areaActionsProvider);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final existing = widget.area;
      if (existing == null) {
        await actions.createArea(ReceptionArea(
          areaId: const Uuid().v4(),
          name: _name.text.trim(),
          description: _desc.text.trim(),
          orderIndex: 0, // the data source appends it after the last area
          isActive: true,
          icon: _icon,
        ));
      } else {
        await actions.updateArea(ReceptionArea(
          areaId: existing.areaId,
          name: _name.text.trim(),
          description: _desc.text.trim(),
          orderIndex: existing.orderIndex,
          isActive: existing.isActive,
          icon: _icon,
        ));
      }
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

    return FormSheetContent(
      title: widget.area == null ? l10n.addArea : l10n.editArea,
      icon: Icons.room_outlined,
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
            TextFormField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.name),
              validator: (v) => _validateName(v, l10n),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _desc,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.description),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.iconOptional, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final e in _iconChoices.entries)
                  ChoiceChip(
                    showCheckmark: false,
                    label: Icon(e.value,
                        size: 20,
                        color: _icon == e.key ? c.onPrimary : c.onSurface),
                    selected: _icon == e.key,
                    selectedColor: c.primary,
                    tooltip: e.key,
                    onSelected: (_) =>
                        setState(() => _icon = _icon == e.key ? null : e.key),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
