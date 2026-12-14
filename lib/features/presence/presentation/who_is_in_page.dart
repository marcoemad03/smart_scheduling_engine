import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/presence/data/presence_repository.dart';
import 'package:reception_workforce_scheduler/features/presence/domain/presence.dart';
import 'package:reception_workforce_scheduler/features/presence/presentation/presence_labels.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// «مين في المستشفى»: one live list, inside first.
class WhoIsInPage extends ConsumerStatefulWidget {
  const WhoIsInPage({super.key});

  @override
  ConsumerState<WhoIsInPage> createState() => _WhoIsInPageState();
}

class _WhoIsInPageState extends ConsumerState<WhoIsInPage> {
  PresenceFilter _filter = PresenceFilter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = ref.watch(hospitalPlaceProvider).valueOrNull;
    final employees = ref.watch(employeesViewModelProvider).valueOrNull;
    final presence = ref.watch(allPresenceProvider);
    final now = DateTime.now();

    Widget body;
    if (place != null && !place.isSet) {
      body = EmptyState(
        icon: Icons.location_off_outlined,
        title: l10n.prPlaceNotSet,
        actionLabel: l10n.prOpenSettings,
        onAction: () => context.go('/admin/settings'),
      );
    } else if (employees == null || !presence.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final byId = {for (final p in presence.value!) p.employeeId: p};
      final all = [
        for (final e in employees)
          if (e.isActive)
            PresenceRow(
                employeeId: e.id, name: e.fullName, presence: byId[e.id]),
      ];
      final rows =
          arrangePresence(all, now: now, filter: _filter, query: _query);
      final inside = countInside(byId.values, now);
      body = ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
          Text(l10n.prInsideNow(inside),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.prHonest,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.md),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.prSearch,
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(spacing: AppSpacing.sm, children: [
            for (final f in PresenceFilter.values)
              ChoiceChip(
                label: Text(switch (f) {
                  PresenceFilter.all => l10n.prFilterAll,
                  PresenceFilter.inside => l10n.prInside,
                  PresenceFilter.outside => l10n.prOutside,
                }),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
          ]),
          const SizedBox(height: AppSpacing.sm),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: Center(child: Text(l10n.prNoOne)),
            )
          else
            Card(
              child: Column(children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _PresenceTile(row: rows[i], now: now),
                ],
              ]),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navWhoIsIn)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: body,
        ),
      ),
    );
  }
}

class _StateDot extends StatelessWidget {
  const _StateDot(this.state);
  final PresenceState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      PresenceState.inside => Tone.success.foreground(context),
      PresenceState.outside => scheme.outline,
      PresenceState.notToday => scheme.outlineVariant,
      PresenceState.locationOff => Tone.warning.foreground(context),
    };
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _PresenceTile extends ConsumerWidget {
  const _PresenceTile({required this.row, required this.now});
  final PresenceRow row;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final p = row.presence;
    final state = presenceState(p, now);
    final times = presenceTimes(l10n, p, now);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return ListTile(
      leading: _StateDot(state),
      minLeadingWidth: 12,
      title: Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [presenceStateLabel(l10n, state), if (times != null) times]
                .join(' · '),
          ),
          if (p != null) Text(presenceUpdated(l10n, p, now), style: muted),
        ],
      ),
      isThreeLine: p != null,
      onTap: () => _showToday(context, ref, row, l10n),
    );
  }

  Future<void> _showToday(BuildContext context, WidgetRef ref, PresenceRow row,
      AppLocalizations l10n) {
    final p = row.presence;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: FutureBuilder<List<PresenceLogEntry>>(
          future: ref
              .read(presenceRepositoryProvider)
              .today(row.employeeId, DateTime.now()),
          builder: (ctx, snap) {
            final entries = snap.data;
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.name, style: Theme.of(ctx).textTheme.titleMedium),
                  Text(l10n.prTodayTitle,
                      style: Theme.of(ctx).textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  if (entries == null)
                    const Center(child: CircularProgressIndicator())
                  else if (entries.isEmpty)
                    Text(l10n.prNotToday)
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(ctx).height * 0.5),
                      child: ListView(shrinkWrap: true, children: [
                        for (final e in entries)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: _StateDot(e.locationOff
                                ? PresenceState.locationOff
                                : e.inside == true
                                    ? PresenceState.inside
                                    : PresenceState.outside),
                            minLeadingWidth: 12,
                            title: Text(presenceClock(l10n, e.at)),
                            subtitle: Text(_entryText(l10n, e)),
                          ),
                      ]),
                    ),
                  if (p?.lastLat != null && p?.lastLng != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        icon: const Icon(Icons.map_outlined),
                        label: Text(l10n.prOpenMap),
                        onPressed: () => launchUrl(
                            mapsLink(p!.lastLat!, p.lastLng!),
                            mode: LaunchMode.externalApplication),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _entryText(AppLocalizations l10n, PresenceLogEntry e) {
    final where = e.locationOff
        ? l10n.prLocationOff
        : e.inside == true
            ? l10n.prInside
            : l10n.prOutside;
    return switch (e.kind) {
      SightingKind.checkIn => '${l10n.prByCheckIn} · $where',
      SightingKind.checkOut => l10n.prByCheckOut,
      SightingKind.open => '${l10n.prByOpen} · $where',
    };
  }
}

/// Dashboard card: «في المستشفى دلوقتي: 7».
class InsideNowCard extends ConsumerWidget {
  const InsideNowCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final place = ref.watch(hospitalPlaceProvider).valueOrNull;
    if (place == null || !place.isSet) return const SizedBox.shrink();
    final all = ref.watch(allPresenceProvider).valueOrNull ?? const [];
    final n = countInside(all, DateTime.now());
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: ListTile(
          leading: Icon(Icons.local_hospital_outlined,
              color: Tone.success.foreground(context)),
          title: Text(l10n.prInsideNow(n)),
          subtitle: Text(l10n.prCardHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go('/admin/presence'),
        ),
      ),
    );
  }
}
