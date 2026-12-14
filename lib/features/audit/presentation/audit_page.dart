import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/audit/data/audit_log.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

typedef ErrorReport = ({
  String id,
  String message,
  String stack,
  String platform,
  DateTime at
});

final errorReportsProvider = StreamProvider<List<ErrorReport>>((ref) {
  ref.watch(authEpochProvider);
  return ref
      .watch(firebaseFirestoreProvider)
      .collection('errorReports')
      .orderBy('at', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              (
                id: d.id,
                message: d.data()['message'] as String? ?? '',
                stack: d.data()['stack'] as String? ?? '',
                platform: d.data()['platform'] as String? ?? '',
                at: (d.data()['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
              )
          ]);
});

/// Who changed what, and which errors people hit.
class AuditPage extends StatelessWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.auTitle),
          bottom: TabBar(tabs: [
            Tab(text: l10n.auTabChanges),
            Tab(text: l10n.auTabErrors),
          ]),
        ),
        body: const TabBarView(children: [_Changes(), _Errors()]),
      ),
    );
  }
}

class _Changes extends ConsumerWidget {
  const _Changes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    String action(String a) => switch (a) {
          'delete' => l10n.auDeleted,
          'publish' => l10n.auPublished,
          'unpublish' => l10n.auUnpublished,
          _ => l10n.auSaved,
        };
    String entity(String e) => switch (e) {
          'employee' => l10n.auEmployee,
          'area' => l10n.auArea,
          'shift' => l10n.auShift,
          'staffing' => l10n.auStaffing,
          _ => l10n.auSchedule,
        };
    IconData icon(String a) => switch (a) {
          'delete' => Icons.delete_outline,
          'publish' => Icons.publish,
          'unpublish' => Icons.unpublished_outlined,
          _ => Icons.edit_outlined,
        };

    return ref.watch(auditLogProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => AppErrorView(
            error: e,
            stack: st,
            page: 'audit',
            onRetry: () => ref.invalidate(auditLogProvider),
          ),
          data: (list) => list.isEmpty
              ? EmptyState(icon: Icons.history, title: l10n.auEmpty)
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final e = list[i];
                    return ListTile(
                      leading: Icon(icon(e.action)),
                      title: Text(
                          '${action(e.action)} · ${entity(e.entity)} · ${e.label}'),
                      subtitle: Text([
                        DateFormat.yMMMd(l10n.localeName).add_Hm().format(e.at),
                        if (e.byEmail.isNotEmpty) e.byEmail,
                      ].join(' · ')),
                    );
                  },
                ),
        );
  }
}

class _Errors extends ConsumerWidget {
  const _Errors();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref.watch(errorReportsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => AppErrorView(
            error: e,
            stack: st,
            page: 'audit-errors',
            onRetry: () => ref.invalidate(errorReportsProvider),
          ),
          data: (list) => list.isEmpty
              ? EmptyState(
                  icon: Icons.verified_outlined, title: l10n.auErrorsEmpty)
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Text(l10n.auErrorsHint,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    for (final e in list)
                      Card(
                        child: ExpansionTile(
                          leading: const Icon(Icons.bug_report_outlined),
                          title: Text(e.message,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                              '${DateFormat.yMMMd(l10n.localeName).add_Hm().format(e.at)} · ${e.platform}'),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: SelectableText(
                                '${e.message}\n\n${e.stack}',
                                textDirection: TextDirection.ltr,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        );
  }
}
