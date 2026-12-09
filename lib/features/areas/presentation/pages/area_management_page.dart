import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';

class AreaManagementPage extends ConsumerWidget {
  const AreaManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areasAsync = ref.watch(areaListViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.areasTitle),
        actions: const [PageHelpButton(), SizedBox(width: 8)],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAreaDialog(context, ref, null),
        child: const Icon(Icons.add),
      ),
      body: areasAsync.when(
        data: (areas) => areas.isEmpty
            ? _emptyState(context)
            : _buildAreaList(context, ref, areas),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
            child: Text(AppLocalizations.of(context)!.errorPrefix('$error'))),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.room_outlined, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(l10n.noAreasYet, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l10n.addFirstArea, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildAreaList(BuildContext context, WidgetRef ref, List<ReceptionArea> areas) {
    return ListView.builder(
      itemCount: areas.length,
      itemBuilder: (context, index) {
        final area = areas[index];
        return Dismissible(
          key: Key(area.areaId),
          direction: DismissDirection.endToStart,
          onDismissed: (direction) => _confirmDelete(context, ref, area),
          background: Container(
            color: Colors.red,
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: area.isActive
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              child: _iconFor(area) ??
                  Text(area.name.isNotEmpty ? area.name.substring(0, 1) : '?'),
            ),
            title: Text(area.name),
            subtitle: Text(area.description.isEmpty
                ? AppLocalizations.of(context)!.noDescription
                : area.description),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: area.isActive,
                  onChanged: (value) => _toggleActive(ref, area, value),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _showAreaDialog(context, ref, area),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget? _iconFor(ReceptionArea area) {
    if (area.icon == null) return null;
    final icon = _iconChoices[area.icon];
    if (icon == null) return null;
    return Icon(icon, color: Colors.white);
  }

  void _toggleActive(WidgetRef ref, ReceptionArea area, bool value) {
    final updated = area.copyWith(isActive: value);
    ref.read(areaActionsProvider).updateArea(updated);
  }

  static const _iconChoices = <String, IconData>{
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

  void _showAreaDialog(BuildContext context, WidgetRef ref, ReceptionArea? area) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: area?.name ?? '');
    final descController = TextEditingController(text: area?.description ?? '');
    String? selectedIcon = area?.icon;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (ctx2, setDialog) => AlertDialog(
          title: Text(area == null ? l10n.addArea : l10n.editArea),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.name),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                decoration: InputDecoration(labelText: l10n.description),
              ),
              const SizedBox(height: 16),
              Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.iconOptional,
                      style: const TextStyle(fontSize: 12))),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: _iconChoices.entries.map((e) {
                  final sel = selectedIcon == e.key;
                  return ChoiceChip(
                    label: Icon(e.value,
                        size: 18,
                        color: sel ? Colors.white : null),
                    selected: sel,
                    selectedColor:
                        Theme.of(ctx2).colorScheme.primary,
                    onSelected: (_) =>
                        setDialog(() => selectedIcon = e.key),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            TextButton(
              onPressed: () {
                final newArea = ReceptionArea(
                  areaId: area?.areaId ?? const Uuid().v4(),
                  name: nameController.text.trim(),
                  description: descController.text.trim(),
                  orderIndex: area?.orderIndex ?? 0,
                  isActive: area?.isActive ?? true,
                  icon: selectedIcon,
                );

                if (nameController.text.trim().isNotEmpty) {
                  if (area == null) {
                    ref.read(areaActionsProvider).createArea(newArea);
                  } else {
                    ref.read(areaActionsProvider).updateArea(newArea);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, ReceptionArea area) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAreaTitle),
        content: Text(l10n.deleteAreaConfirm(area.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () {
              ref.read(areaActionsProvider).deleteArea(area.areaId);
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}