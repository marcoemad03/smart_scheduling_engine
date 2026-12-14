import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/whatsapp_link.dart';
import 'package:reception_workforce_scheduler/features/settings/data/reminder_settings.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Settings card for the automatic clock-in/clock-out reminders.
class ReminderSettingsSection extends ConsumerStatefulWidget {
  const ReminderSettingsSection({super.key});

  @override
  ConsumerState<ReminderSettingsSection> createState() =>
      _ReminderSettingsSectionState();
}

class _ReminderSettingsSectionState
    extends ConsumerState<ReminderSettingsSection> {
  final _start = TextEditingController();
  final _end = TextEditingController();
  bool _enabled = true;
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  void _load(ReminderSettings s) {
    if (_loaded) return;
    _loaded = true;
    _enabled = s.enabled;
    _start.text = '${s.minutesBeforeStart}';
    _end.text = '${s.minutesBeforeEnd}';
  }

  int _minutes(TextEditingController c) =>
      int.tryParse(toAsciiDigits(c.text.trim())) ?? 5;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(reminderSettingsRepositoryProvider).save(
            enabled: _enabled,
            minutesBeforeStart: _minutes(_start),
            minutesBeforeEnd: _minutes(_end),
          );
      messenger.showTop(SnackBar(content: Text(l10n.rmSaved)));
    } catch (e, st) {
      logUserError(e, st, page: 'settings', operation: 'save-reminders');
      messenger.showTop(SnackBar(content: Text(friendlyError(l10n, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final s = ref.watch(reminderSettingsProvider).valueOrNull;
    if (s == null) return const SizedBox.shrink();
    _load(s);

    Widget minutesField(TextEditingController c, String label) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: TextField(
            controller: c,
            enabled: _enabled,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]')),
              LengthLimitingTextInputFormatter(3),
            ],
            decoration: InputDecoration(labelText: label),
          ),
        );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.rmSection,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(l10n.rmHint, style: theme.textTheme.bodySmall),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.rmEnabled),
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
            minutesField(_start, l10n.rmBeforeStart),
            minutesField(_end, l10n.rmBeforeEnd),
            const SizedBox(height: AppSpacing.md),
            InfoBanner(
              tone: s.lastRunAt == null || s.isStale(DateTime.now())
                  ? Tone.warning
                  : Tone.neutral,
              message: s.lastRunAt == null
                  ? l10n.rmNeverRan
                  : s.isStale(DateTime.now())
                      ? l10n.rmStale(DateFormat.yMMMd(l10n.localeName)
                          .add_jm()
                          .format(s.lastRunAt!))
                      : l10n.rmLastRun(DateFormat.yMMMd(l10n.localeName)
                          .add_jm()
                          .format(s.lastRunAt!)),
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.save),
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
