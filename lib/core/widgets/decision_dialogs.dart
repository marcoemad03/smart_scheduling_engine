import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Approve / reject as labelled buttons, so the choice never hides behind an
/// icon (F28).
class DecisionButtons extends StatelessWidget {
  const DecisionButtons({
    super.key,
    required this.onApprove,
    required this.onReject,
  });

  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.check, size: 18),
          label: Text(l10n.decisionApprove),
          onPressed: onApprove,
        ),
        OutlinedButton.icon(
          icon: Icon(Icons.close, size: 18, color: scheme.error),
          label:
              Text(l10n.decisionReject, style: TextStyle(color: scheme.error)),
          onPressed: onReject,
        ),
      ],
    );
  }
}

/// Asks for an optional note before rejecting. Returns the note (possibly
/// empty) when confirmed, or null when the manager backs out.
Future<String?> askRejectNote(BuildContext context, String title) =>
    showDialog<String>(
      context: context,
      builder: (_) => _RejectNoteDialog(title: title),
    );

class _RejectNoteDialog extends StatefulWidget {
  const _RejectNoteDialog({required this.title});
  final String title;

  @override
  State<_RejectNoteDialog> createState() => _RejectNoteDialogState();
}

class _RejectNoteDialogState extends State<_RejectNoteDialog> {
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 380,
        child: TextField(
          controller: _notes,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          decoration: InputDecoration(labelText: l10n.decisionNotesLabel),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.pop(context, _notes.text.trim()),
          child: Text(l10n.decisionReject),
        ),
      ],
    );
  }
}

/// "Tue, Dec 16 • 08:00–16:00" in the reader's language.
String shiftWindowLabel(AppLocalizations l10n, DateTime start, DateTime end) {
  final day = DateFormat('EEE, MMM d', l10n.localeName).format(start);
  final hm = DateFormat('HH:mm', l10n.localeName);
  return '$day • ${hm.format(start)}–${hm.format(end)}';
}
