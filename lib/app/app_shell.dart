import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/locale/locale_providers.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// One destination of the app shell.
class ShellItem {
  final IconData icon;
  final String label;
  final String route;

  /// Unread/pending counter shown as a badge (0 = none).
  final int badge;

  /// Shown in the phone's bottom bar (at most [AppShell.maxPinned]); the rest
  /// go under "More".
  final bool pinned;

  /// Other routes that should highlight this item (e.g. a sub-view).
  final List<String> alsoRoutes;

  const ShellItem({
    required this.icon,
    required this.label,
    required this.route,
    this.badge = 0,
    this.pinned = false,
    this.alsoRoutes = const [],
  });
}

/// A titled run of destinations ("Scheduling", "Team", …). Groups keep a long
/// menu scannable.
class ShellGroup {
  final String? label;
  final List<ShellItem> items;
  const ShellGroup({this.label, required this.items});
}

/// Responsive shell shared by the admin and employee areas.
///
/// * >= 1000 px: full sidebar with grouped, labelled destinations
/// * 600 - 1000 px: icon rail (labels in tooltips)
/// * < 600 px: bottom bar with the pinned destinations plus "More", which
///   opens the full grouped list
class AppShell extends ConsumerWidget {
  final List<ShellGroup> groups;
  final String helpRoute;
  final Widget child;

  static const int maxPinned = 4;
  static const double wideBreakpoint = 1000;
  static const double phoneBreakpoint = 600;

  const AppShell({
    super.key,
    required this.groups,
    required this.helpRoute,
    required this.child,
  });

  List<ShellItem> get _all => [for (final g in groups) ...g.items];

  /// Route of the item whose route is the longest prefix of the location, so
  /// nested pages keep their parent highlighted. Dashboards match exactly.
  String? _selectedRoute(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    if (path == helpRoute) return helpRoute;
    String? best;
    var bestLength = -1;
    for (final item in _all) {
      for (final route in [item.route, ...item.alsoRoutes]) {
        final isRoot = route.split('/').length <= 2;
        final matches =
            path == route || (!isRoot && path.startsWith('$route/'));
        if (matches && route.length > bestLength) {
          best = item.route;
          bestLength = route.length;
        }
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = _selectedRoute(context);
    final width = MediaQuery.sizeOf(context).width;
    if (width < phoneBreakpoint) return _phone(context, ref, selected);
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            width >= wideBreakpoint
                ? _Sidebar(
                    groups: groups, helpRoute: helpRoute, selected: selected)
                : _Rail(
                    groups: groups, helpRoute: helpRoute, selected: selected),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  Widget _phone(BuildContext context, WidgetRef ref, String? selected) {
    final l10n = AppLocalizations.of(context)!;
    var pinned = _all.where((i) => i.pinned).take(maxPinned).toList();
    if (pinned.isEmpty) pinned = _all.take(maxPinned).toList();
    final inBar = pinned.indexWhere((i) => i.route == selected);
    final barIndex = inBar >= 0 ? inBar : pinned.length; // "More" otherwise

    return Scaffold(
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: barIndex,
        // Every tab keeps its name under the icon (F8).
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) {
          if (i < pinned.length) {
            context.go(pinned[i].route);
          } else {
            _showMore(context, selected);
          }
        },
        destinations: [
          for (final item in pinned)
            NavigationDestination(icon: _icon(item), label: item.label),
          NavigationDestination(icon: const Icon(Icons.menu), label: l10n.more),
        ],
      ),
    );
  }

  void _showMore(BuildContext context, String? selected) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (ctx, controller) => Consumer(
          builder: (ctx, ref, _) {
            final l10n = AppLocalizations.of(ctx)!;
            return ListView(
              controller: controller,
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                for (final g in groups) ...[
                  if (g.label != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.xl,
                          AppSpacing.md, AppSpacing.xl, AppSpacing.xs),
                      child: Text(g.label!,
                          style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                              color:
                                  Theme.of(ctx).colorScheme.onSurfaceVariant)),
                    ),
                  for (final item in g.items)
                    ListTile(
                      selected: item.route == selected,
                      leading: _icon(item),
                      title: Text(item.label),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.go(item.route);
                      },
                    ),
                ],
                const Divider(height: AppSpacing.xl),
                ListTile(
                  selected: selected == helpRoute,
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(l10n.navHelp),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.go(helpRoute);
                  },
                ),
                const _LanguageTile(),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(l10n.logout),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmLogout(context, ref);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

Widget _icon(ShellItem item) {
  final icon = Icon(item.icon);
  if (item.badge <= 0) return icon;
  return Badge.count(count: item.badge, child: icon);
}

// ─────────────────────────── wide: sidebar ───────────────────────────

class _Sidebar extends ConsumerWidget {
  final List<ShellGroup> groups;
  final String helpRoute;
  final String? selected;
  const _Sidebar(
      {required this.groups, required this.helpRoute, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final email = ref.watch(authUserProvider).valueOrNull?.email;

    return Container(
      width: 264,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: BorderDirectional(
            end: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Column(
        children: [
          const _Brand(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              children: [
                for (final g in groups) ...[
                  if (g.label != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md,
                          AppSpacing.lg, AppSpacing.md, AppSpacing.xs),
                      child: Text(g.label!,
                          style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              letterSpacing: 0.4)),
                    ),
                  for (final item in g.items)
                    _NavTile(
                      item: item,
                      selected: item.route == selected,
                      onTap: () => context.go(item.route),
                    ),
                ],
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                _NavTile(
                  item: ShellItem(
                      icon: Icons.menu_book_outlined,
                      label: l10n.navHelp,
                      route: helpRoute),
                  selected: selected == helpRoute,
                  onTap: () => context.go(helpRoute),
                ),
                const _LanguageTile(dense: true),
                if (email != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                    child: Row(
                      children: [
                        Icon(Icons.account_circle_outlined,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(email,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                        ),
                      ],
                    ),
                  ),
                _NavTile(
                  item: ShellItem(
                      icon: Icons.logout, label: l10n.logout, route: ''),
                  selected: false,
                  onTap: () => _confirmLogout(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Image.asset('assets/images/logo.jpg',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                      width: 40,
                      height: 40,
                      color: theme.colorScheme.primaryContainer,
                      child: Icon(Icons.local_hospital_outlined,
                          color: theme.colorScheme.onPrimaryContainer),
                    )),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(l10n.appName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final ShellItem item;
  final bool selected;
  final VoidCallback onTap;
  const _NavTile(
      {required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final fg = selected ? c.onPrimaryContainer : c.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Material(
          color: selected ? c.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    IconTheme(
                      data: IconThemeData(color: fg, size: 22),
                      child: _icon(item),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        item.label,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: fg,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────── medium: icon rail ───────────────────────────

class _Rail extends ConsumerWidget {
  final List<ShellGroup> groups;
  final String helpRoute;
  final String? selected;
  const _Rail(
      {required this.groups, required this.helpRoute, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    Widget button(ShellItem item, bool isSelected, VoidCallback onTap) {
      final c = theme.colorScheme;
      return Tooltip(
        message: item.label,
        child: Semantics(
          button: true,
          selected: isSelected,
          label: item.label,
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Material(
              color: isSelected ? c.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: onTap,
                child: SizedBox(
                  width: 52,
                  height: 48,
                  child: IconTheme(
                    data: IconThemeData(
                        color: isSelected ? c.onPrimaryContainer : c.onSurface),
                    child: Center(child: _icon(item)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 76,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: BorderDirectional(
            end: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Image.asset('assets/images/logo.jpg',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const SizedBox(width: 40, height: 40)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              children: [
                for (var gi = 0; gi < groups.length; gi++) ...[
                  if (gi > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                      child: Divider(),
                    ),
                  for (final item in groups[gi].items)
                    Center(
                      child: button(item, item.route == selected,
                          () => context.go(item.route)),
                    ),
                ],
              ],
            ),
          ),
          const Divider(),
          button(
            ShellItem(
                icon: Icons.menu_book_outlined,
                label: l10n.navHelp,
                route: helpRoute),
            selected == helpRoute,
            () => context.go(helpRoute),
          ),
          button(
            ShellItem(
                icon: Icons.translate,
                label: Localizations.localeOf(context).languageCode == 'ar'
                    ? 'English'
                    : 'العربية',
                route: ''),
            false,
            () => _toggleLanguage(ref),
          ),
          button(
            ShellItem(icon: Icons.logout, label: l10n.logout, route: ''),
            false,
            () => _confirmLogout(context, ref),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

// ─────────────────────────── shared bits ───────────────────────────

void _toggleLanguage(WidgetRef ref) {
  final current = ref.read(localeControllerProvider).languageCode;
  ref
      .read(localeControllerProvider.notifier)
      .setLocale(Locale(current == 'ar' ? 'en' : 'ar'));
}

class _LanguageTile extends ConsumerWidget {
  final bool dense;
  const _LanguageTile({this.dense = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final label = isArabic ? 'English' : 'العربية';
    if (dense) {
      return _NavTile(
        item: ShellItem(icon: Icons.translate, label: label, route: ''),
        selected: false,
        onTap: () => _toggleLanguage(ref),
      );
    }
    return ListTile(
      leading: const Icon(Icons.translate),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        _toggleLanguage(ref);
      },
    );
  }
}

Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  // Read before the await: [ref] may belong to the "More" sheet, which is
  // already closed (and its ref disposed) by the time the dialog returns.
  final auth = ref.read(authViewModelProvider.notifier);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.logout),
      content: Text(l10n.logoutConfirm),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.logout)),
      ],
    ),
  );
  if (confirmed == true) await auth.signOut();
}
