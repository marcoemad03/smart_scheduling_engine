import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/error_feedback.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/presence/data/location_source.dart';
import 'package:reception_workforce_scheduler/features/presence/data/presence_repository.dart';
import 'package:reception_workforce_scheduler/features/presence/domain/presence.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/whatsapp_link.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Settings card: where the hospital is and how far still counts as inside.
class HospitalPlaceSection extends ConsumerStatefulWidget {
  const HospitalPlaceSection({super.key});

  @override
  ConsumerState<HospitalPlaceSection> createState() =>
      _HospitalPlaceSectionState();
}

class _HospitalPlaceSectionState extends ConsumerState<HospitalPlaceSection> {
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  final _radius = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  bool _locating = false;

  @override
  void dispose() {
    _lat.dispose();
    _lng.dispose();
    _radius.dispose();
    super.dispose();
  }

  void _load(HospitalPlace p) {
    if (_loaded) return;
    _loaded = true;
    _lat.text = p.lat?.toStringAsFixed(6) ?? '';
    _lng.text = p.lng?.toStringAsFixed(6) ?? '';
    _radius.text = '${p.radiusM}';
  }

  double? _num(TextEditingController c) =>
      double.tryParse(toAsciiDigits(c.text.trim()).replaceAll('٫', '.'));

  Future<void> _useMine() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    final source = ref.read(locationSourceProvider);
    final fix = await source.allowed(ask: true) ? await source.current() : null;
    if (!mounted) return;
    setState(() => _locating = false);
    if (fix == null) {
      messenger.showTop(SnackBar(content: Text(l10n.prHereFailed)));
      return;
    }
    setState(() {
      _lat.text = fix.lat.toStringAsFixed(6);
      _lng.text = fix.lng.toStringAsFixed(6);
    });
    messenger.showTop(
        SnackBar(content: Text(l10n.prHereDone(fix.accuracyM.round()))));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final lat = _num(_lat), lng = _num(_lng);
    final radius = _num(_radius)?.round() ?? HospitalPlace.defaultRadiusM;
    if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) {
      messenger.showTop(SnackBar(content: Text(l10n.prBadPoint)));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(presenceRepositoryProvider)
          .savePlace(lat: lat, lng: lng, radiusM: radius);
      messenger.showTop(SnackBar(content: Text(l10n.prSaved)));
    } catch (e, st) {
      logUserError(e, st, page: 'settings', operation: 'save-hospital-place');
      messenger.showTop(SnackBar(content: Text(friendlyError(l10n, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final place = ref.watch(hospitalPlaceProvider).valueOrNull;
    if (place == null) return const SizedBox.shrink();
    _load(place);

    Widget field(TextEditingController c, String label,
            {bool decimals = true}) =>
        Expanded(
          child: TextField(
            controller: c,
            keyboardType: TextInputType.numberWithOptions(
                decimal: decimals, signed: decimals),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(decimals ? r'[0-9٠-٩۰-۹.٫\-]' : r'[0-9٠-٩۰-۹]')),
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
            Text(l10n.prPlaceTitle,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(l10n.prPlaceHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            if (!place.isSet) ...[
              InfoBanner(tone: Tone.warning, message: l10n.prPlaceNotSet),
              const SizedBox(height: AppSpacing.md),
            ],
            OutlinedButton.icon(
              icon: _locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
              label: Text(l10n.prUseHere),
              onPressed: _locating ? null : _useMine,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              field(_lat, l10n.prLat),
              const SizedBox(width: AppSpacing.md),
              field(_lng, l10n.prLng),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              field(_radius, l10n.prRadius, decimals: false),
            ]),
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
