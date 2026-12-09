import 'package:flutter/material.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';

/// Drag-and-drop editor for [preferredAreaIds]. Area labels come from
/// [areas] — names are never hardcoded.
class PreferredAreasEditor extends StatelessWidget {
  final List<ReceptionArea> areas;
  final List<String> preferredAreaIds;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;

  const PreferredAreasEditor({
    Key? key,
    required this.areas,
    required this.preferredAreaIds,
    required this.onChanged,
    this.enabled = true,
  }) : super(key: key);

  Map<String, ReceptionArea> get _byId => {
        for (final a in areas) a.areaId: a,
      };

  List<ReceptionArea> get _activeAreas =>
      areas.where((a) => a.isActive).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final names = _byId;
    final orderedIds = preferredAreaIds
        .where((id) => names.containsKey(id))
        .toList();
    final remaining = _activeAreas
        .where((a) => !orderedIds.contains(a.areaId))
        .toSet()
        .toList();
    
    final uniqueRemaining = <String, ReceptionArea>{};
    for (final a in remaining) {
      uniqueRemaining[a.areaId] = a;
    }
    final dedupedRemaining = uniqueRemaining.values.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.preferredAreas,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Colors.blueGrey)),
        Text(l10n.preferredAreasHint,
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 8),
        if (orderedIds.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l10n.preferredAreasEmpty,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          )
        else
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: enabled,
            onReorder: enabled
                ? (oldIndex, newIndex) {
                    final next = [...orderedIds];
                    if (newIndex > oldIndex) newIndex -= 1;
                    final id = next.removeAt(oldIndex);
                    next.insert(newIndex, id);
                    onChanged(next);
                  }
                : (_, __) {},
            children: [
              for (var i = 0; i < orderedIds.length; i++)
                ListTile(
                  key: ValueKey(orderedIds[i]),
                  dense: true,
                  leading: CircleAvatar(
                    radius: 12,
                    child: Text('${i + 1}',
                        style: const TextStyle(fontSize: 11)),
                  ),
                  title: Text(
                    names[orderedIds[i]]?.name ?? orderedIds[i],
                    style: const TextStyle(fontSize: 13),
                  ),
                  trailing: enabled
                      ? Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                size: 18),
                            tooltip: l10n.delete,
                            onPressed: () {
                              final next = [...orderedIds]..removeAt(i);
                              onChanged(next);
                            },
                          ),
                          const Icon(Icons.drag_handle, size: 20),
                        ])
                      : null,
                ),
            ],
          ),
        if (enabled && dedupedRemaining.isNotEmpty)
          DropdownButton<String>(
            isExpanded: true,
            hint: Text(l10n.addPreferredArea),
            items: dedupedRemaining
                .map((a) => DropdownMenuItem(
                      value: a.areaId,
                      child: Text(a.name),
                    ))
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              onChanged([...orderedIds, id]);
            },
          ),
      ],
    );
  }
}
