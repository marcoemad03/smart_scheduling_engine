import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/responses/data/shift_responses.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Admin view of how employees answered their published shifts.
class ShiftResponsesPage extends ConsumerStatefulWidget {
  const ShiftResponsesPage({super.key});

  @override
  ConsumerState<ShiftResponsesPage> createState() => _ShiftResponsesPageState();
}

class _ShiftResponsesPageState extends ConsumerState<ShiftResponsesPage> {
  bool _declinedOnly = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(allShiftResponsesProvider);
    final names = {
      for (final e
          in ref.watch(employeesViewModelProvider).valueOrNull ?? const [])
        e.id: e.fullName
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.srTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(
          message: l10n.errorPrefix('$e'),
          retryLabel: l10n.tryAgain,
          onRetry: () => ref.invalidate(allShiftResponsesProvider),
        ),
        data: (all) {
          final list = _declinedOnly
              ? all
                  .where((r) => r.status == ShiftResponseStatus.declined)
                  .toList()
              : all;
          return PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.srHint,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: true, label: Text(l10n.srDeclined)),
                    ButtonSegment(value: false, label: Text(l10n.srAll)),
                  ],
                  selected: {_declinedOnly},
                  onSelectionChanged: (s) =>
                      setState(() => _declinedOnly = s.first),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (list.isEmpty)
                  EmptyState(
                    icon: Icons.mark_email_read_outlined,
                    title: _declinedOnly ? l10n.srNoDeclined : l10n.srNone,
                  )
                else
                  for (final r in list)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          r.status == ShiftResponseStatus.declined
                              ? Icons.cancel_outlined
                              : Icons.check_circle_outline,
                          color: r.status == ShiftResponseStatus.declined
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(names[r.employeeId] ?? r.employeeId),
                        subtitle: Text([
                          r.status == ShiftResponseStatus.declined
                              ? l10n.srDeclinedLabel
                              : l10n.srConfirmedLabel,
                          if (r.shiftStart != null)
                            l10n.srShift(DateFormat.MMMEd(l10n.localeName)
                                .add_Hm()
                                .format(r.shiftStart!)),
                          if (r.note.isNotEmpty) r.note,
                        ].join(' · ')),
                        trailing: TextButton(
                          onPressed: () => context.go('/admin/schedules'),
                          child: Text(l10n.srOpenSchedule),
                        ),
                      ),
                    ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }
}
