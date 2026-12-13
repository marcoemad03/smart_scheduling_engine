import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/services/employee_account_service.dart';
import 'package:reception_workforce_scheduler/features/employees/presentation/pages/employee_form.dart';
import 'package:reception_workforce_scheduler/features/help/help_page.dart';
import 'package:reception_workforce_scheduler/features/schedules/presentation/providers/scheduler_providers.dart';
import 'package:reception_workforce_scheduler/features/setup/domain/usage_checker.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

export 'package:reception_workforce_scheduler/features/employees/presentation/pages/employee_form.dart'
    show localizeAccountError;

/// Number of assignments per employee for the current week, shown on each card.
final weekShiftCountsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  final weekStart = DateTimeUtils.getStartOfWeek(DateTime.now());
  final schedule = await repository.getScheduleByWeek(weekStart);
  final counts = <String, int>{};
  if (schedule == null) return counts;
  for (final a in schedule.assignments) {
    counts[a.employeeId] = (counts[a.employeeId] ?? 0) + 1;
  }
  return counts;
});

enum _StatusFilter { all, active, inactive }

class EmployeeListPage extends ConsumerStatefulWidget {
  const EmployeeListPage({super.key});

  @override
  ConsumerState<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends ConsumerState<EmployeeListPage> {
  String _query = '';
  _StatusFilter _status = _StatusFilter.all;
  String? _areaFilter;

  bool get _filtering =>
      _query.isNotEmpty || _status != _StatusFilter.all || _areaFilter != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final employeesAsync = ref.watch(employeesViewModelProvider);
    final areas = ref.watch(areaListViewModelProvider).valueOrNull ?? const [];
    final counts =
        ref.watch(weekShiftCountsProvider).valueOrNull ?? const <String, int>{};
    final areaNames = {for (final a in areas) a.areaId: a.name};

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.employeesTitle),
        actions: const [PageHelpButton(), SizedBox(width: AppSpacing.sm)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: Text(l10n.addEmployee),
        onPressed: () => showEmployeeForm(context),
      ),
      body: employeesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(
          message: l10n.errorPrefix('$e'),
          retryLabel: l10n.tryAgain,
          onRetry: () => ref.invalidate(employeesViewModelProvider),
        ),
        data: (all) {
          if (all.isEmpty) {
            return EmptyState(
              icon: Icons.people_outline,
              title: l10n.noEmployeesFound,
              message: l10n.emptyEmployeesHint,
              actionLabel: l10n.addEmployee,
              onAction: () => showEmployeeForm(context),
            );
          }
          final q = _query.trim().toLowerCase();
          final list = all.where((e) {
            if (_status == _StatusFilter.active && !e.isActive) return false;
            if (_status == _StatusFilter.inactive && e.isActive) return false;
            if (_areaFilter != null && !e.isAllowedInArea(_areaFilter!)) {
              return false;
            }
            if (q.isEmpty) return true;
            return e.fullName.toLowerCase().contains(q) ||
                e.email.toLowerCase().contains(q) ||
                e.employeeCode.toLowerCase().contains(q);
          }).toList();

          return PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _filters(context, areas, all.length, list.length),
                const SizedBox(height: AppSpacing.lg),
                if (list.isEmpty)
                  EmptyState(
                    icon: Icons.search_off,
                    title: l10n.noEmployeesFound,
                    actionLabel: _filtering ? l10n.fxClearFilters : null,
                    onAction: _filtering
                        ? () => setState(() {
                              _query = '';
                              _status = _StatusFilter.all;
                              _areaFilter = null;
                            })
                        : null,
                  )
                else
                  LayoutBuilder(builder: (context, c) {
                    const gap = AppSpacing.md;
                    final cols = c.maxWidth >= 860 ? 2 : 1;
                    final w = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final e in list)
                          SizedBox(
                            width: w,
                            child: _EmployeeCard(
                              employee: e,
                              areaNames: areaNames,
                              shiftsThisWeek: counts[e.id] ?? 0,
                            ),
                          ),
                      ],
                    );
                  }),
                const SizedBox(height: 96),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filters(BuildContext context, List areas, int total, int shown) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 240, maxWidth: 360),
          // Merged so screen readers announce the hint on the field itself.
          child: MergeSemantics(
            child: SearchBar(
              hintText: l10n.searchEmployeesHint,
              leading: const Icon(Icons.search_outlined),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
        SegmentedButton<_StatusFilter>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
                value: _StatusFilter.all, label: Text(l10n.filterAllStatuses)),
            ButtonSegment(
                value: _StatusFilter.active, label: Text(l10n.active)),
            ButtonSegment(
                value: _StatusFilter.inactive, label: Text(l10n.inactive)),
          ],
          selected: {_status},
          onSelectionChanged: (s) => setState(() => _status = s.first),
        ),
        if (areas.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: DropdownButton<String?>(
              value: _areaFilter,
              isExpanded: true,
              itemHeight: null,
              hint: Text(l10n.filterByArea),
              items: [
                DropdownMenuItem<String?>(
                    value: null, child: Text(l10n.filterByArea)),
                for (final a in areas)
                  DropdownMenuItem<String?>(
                      value: a.areaId, child: Text(a.name)),
              ],
              onChanged: (v) => setState(() => _areaFilter = v),
            ),
          ),
      ],
    );
  }
}

class _EmployeeCard extends ConsumerWidget {
  final Employee employee;
  final Map<String, String> areaNames;
  final int shiftsThisWeek;

  const _EmployeeCard({
    required this.employee,
    required this.areaNames,
    required this.shiftsThisWeek,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final e = employee;
    final areas = e.allowedAreaIds.isEmpty
        ? l10n.allAreas
        : e.allowedAreaIds.map((id) => areaNames[id] ?? id).join(', ');

    return Card(
      child: Opacity(
        opacity: e.isActive ? 1 : 0.65,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => context.go('/admin/employees/${e.id}'),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.sm, AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: c.primaryContainer,
                  child: Text(
                      e.firstName.isEmpty
                          ? '?'
                          : e.firstName.characters.first.toUpperCase(),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: c.onPrimaryContainer)),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.fullName,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text(
                          [
                            if (e.employeeCode.isNotEmpty) e.employeeCode,
                            e.email,
                          ].join(' · '),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: c.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          StatusPill(
                              label: e.isActive ? l10n.active : l10n.inactive,
                              tone: e.isActive ? Tone.success : Tone.neutral),
                          StatusPill(
                              label: e.hasAccount
                                  ? l10n.accountLinked
                                  : l10n.accountNotLinked,
                              tone: e.hasAccount ? Tone.info : Tone.neutral,
                              icon: e.hasAccount
                                  ? Icons.verified_user_outlined
                                  : Icons.person_off_outlined),
                          StatusPill(
                              label: l10n.boardHours(
                                  e.maxWeeklyHours.toStringAsFixed(0)),
                              tone: Tone.neutral,
                              icon: Icons.schedule),
                          StatusPill(
                              label: '$shiftsThisWeek ${l10n.colShiftsWeek}',
                              tone:
                                  shiftsThisWeek > 0 ? Tone.info : Tone.neutral,
                              icon: Icons.event_available_outlined),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(areas,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: c.onSurfaceVariant),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: l10n.fxMoreActions,
                  onSelected: (v) => _onAction(context, ref, v),
                  itemBuilder: (_) => [
                    _item('details', Icons.info_outline, l10n.viewDetails),
                    _item('edit', Icons.edit_outlined, l10n.edit),
                    _item(
                        'toggle',
                        e.isActive ? Icons.toggle_off : Icons.toggle_on,
                        e.isActive ? l10n.deactivate : l10n.activate),
                    if (e.hasAccount)
                      _item('reset', Icons.lock_reset_outlined,
                          l10n.resetPassword),
                    _item('delete', Icons.delete_outline, l10n.delete,
                        danger: true),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _item(String value, IconData icon, String label,
      {bool danger = false}) {
    return PopupMenuItem(
      value: value,
      child: Builder(builder: (context) {
        final c = Theme.of(context).colorScheme;
        return ListTile(
          leading: Icon(icon, color: danger ? c.error : null),
          title: Text(label),
        );
      }),
    );
  }

  Future<void> _onAction(BuildContext context, WidgetRef ref, String v) async {
    final vm = ref.read(employeesViewModelProvider.notifier);
    switch (v) {
      case 'details':
        context.go('/admin/employees/${employee.id}');
      case 'edit':
        await showEmployeeForm(context, employee: employee);
      case 'toggle':
        await vm.setActive(employee, !employee.isActive);
      case 'reset':
        await _resetPassword(context, ref);
      case 'delete':
        await _delete(context, ref);
    }
  }

  Future<void> _resetPassword(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(employeeAccountServiceProvider)
          .sendPasswordReset(employee.email);
      messenger.showTop(
          SnackBar(content: Text(l10n.resetPasswordSent(employee.email))));
    } catch (_) {
      messenger.showTop(SnackBar(content: Text(l10n.accountUnknownError)));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final vm = ref.read(employeesViewModelProvider.notifier);
    final usage = ref.read(usageCheckerProvider);
    final shifts = await usage.shiftsForEmployee(employee.id);
    if (!context.mounted) return;

    // true = delete, false = deactivate, null = cancel.
    final choice = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteEmployeeTitle),
        content: Text([
          l10n.deleteEmployeeBody(employee.fullName),
          if (shifts > 0) l10n.fxEmployeeShiftsWarn(shifts),
        ].join('\n\n')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          if (employee.isActive)
            OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.fxDeactivateInstead)),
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
    if (choice == null) return;
    if (choice == false) {
      await vm.setActive(employee, false);
      return;
    }
    await usage.removeEmployeeShifts(employee.id);
    await vm.delete(employee);
    messenger
      ..clearSnackBars()
      ..showTop(
          SnackBar(content: Text(l10n.fxDeleted(employee.fullName))));
  }
}
