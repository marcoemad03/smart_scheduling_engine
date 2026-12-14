import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Profile photos live in `employeePhotos/{employeeId}` as one small square
/// JPEG (base64), so the free Firebase plan needs no file storage and the
/// rules can let each person change only their own photo.
class EmployeePhotos {
  EmployeePhotos(this._db);

  final FirebaseFirestore _db;

  /// Side of the stored square, in pixels.
  static const size = 192;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('employeePhotos');

  /// Every photo, by employee id; updates live.
  Stream<Map<String, Uint8List>> watchAll() => _col.snapshots().map((s) => {
        for (final d in s.docs)
          if ((d.data()['photo'] as String? ?? '').isNotEmpty)
            d.id: base64Decode(d.data()['photo'] as String),
      });

  /// Lets the person pick a picture, shrinks it to a [size] square and saves
  /// it for [employeeId]. Returns false when nothing was picked.
  Future<bool> pickAndSave(String employeeId) async {
    final picked = await FilePicker.pickFiles(type: FileType.image);
    if (picked.isEmpty) return false;
    final bytes = await picked.first.readAsBytes();
    final jpeg = await shrink(bytes);
    await _col.doc(employeeId).set({
      'photo': base64Encode(jpeg),
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': FirebaseAuth.instance.currentUser?.uid ?? '',
    });
    return true;
  }

  Future<void> remove(String employeeId) => _col.doc(employeeId).delete();

  /// Center-cropped [size] square JPEG. The engine decodes at a reduced size
  /// first, so even a large phone photo is quick to handle.
  static Future<Uint8List> shrink(Uint8List bytes) async {
    final probe = await ui.instantiateImageCodec(bytes);
    final first = (await probe.getNextFrame()).image;
    final w = first.width, h = first.height;
    first.dispose();
    probe.dispose();
    // Decode with the short side at 2x the target, keeping the aspect ratio.
    final scale = (size * 2) / (w < h ? w : h);
    final codec = await ui.instantiateImageCodec(bytes,
        targetWidth: scale < 1 ? (w * scale).round() : w,
        targetHeight: scale < 1 ? (h * scale).round() : h);
    final frame = (await codec.getNextFrame()).image;
    final rgba = await frame.toByteData(format: ui.ImageByteFormat.rawRgba);
    final decoded = img.Image.fromBytes(
        width: frame.width,
        height: frame.height,
        bytes: rgba!.buffer,
        numChannels: 4);
    frame.dispose();
    codec.dispose();
    final square = img.copyResizeCropSquare(decoded, size: size);
    return Uint8List.fromList(img.encodeJpg(square, quality: 78));
  }
}

final employeePhotosServiceProvider = Provider<EmployeePhotos>(
    (ref) => EmployeePhotos(ref.watch(firebaseFirestoreProvider)));

/// All photos by employee id (empty map until loaded or when offline).
final employeePhotosProvider = StreamProvider<Map<String, Uint8List>>((ref) {
  ref.watch(authEpochProvider);
  return ref.watch(employeePhotosServiceProvider).watchAll();
});

/// Round photo of an employee, or their initials when there is none.
class EmployeeAvatar extends ConsumerWidget {
  const EmployeeAvatar({
    super.key,
    required this.employeeId,
    required this.name,
    this.radius = 18,
  });

  final String employeeId;
  final String name;
  final double radius;

  static String initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}${parts[1].characters.first}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final photo = ref.watch(
        employeePhotosProvider.select((v) => v.valueOrNull?[employeeId]));
    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        foregroundImage: photo == null ? null : MemoryImage(photo),
        child: Text(initials(name),
            style: TextStyle(
                fontSize: radius * 0.75, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// A large avatar with a camera button to set or replace the photo, and a
/// remove option when one exists. Used on the profile (own photo) and on the
/// admin's employee page (anyone's photo).
class EditableEmployeePhoto extends ConsumerStatefulWidget {
  const EditableEmployeePhoto({
    super.key,
    required this.employeeId,
    required this.name,
    this.radius = 40,
  });

  final String employeeId;
  final String name;
  final double radius;

  @override
  ConsumerState<EditableEmployeePhoto> createState() =>
      _EditableEmployeePhotoState();
}

class _EditableEmployeePhotoState extends ConsumerState<EditableEmployeePhoto> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      messenger.showTop(SnackBar(content: Text(l10n.photoFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final service = ref.read(employeePhotosServiceProvider);
    final hasPhoto = ref.watch(employeePhotosProvider
        .select((v) => v.valueOrNull?.containsKey(widget.employeeId) ?? false));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            EmployeeAvatar(
                employeeId: widget.employeeId,
                name: widget.name,
                radius: widget.radius),
            // Sits on the avatar's edge, ringed in the surface colour, so it
            // never covers the initials.
            PositionedDirectional(
              end: -14,
              bottom: -10,
              child: Material(
                color: scheme.primary,
                shape: CircleBorder(
                    side: BorderSide(color: scheme.surface, width: 3)),
                child: IconButton(
                  tooltip: l10n.photoChange,
                  color: scheme.onPrimary,
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  icon: _busy
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: scheme.onPrimary))
                      : const Icon(Icons.photo_camera_outlined),
                  onPressed: _busy
                      ? null
                      : () =>
                          _run(() => service.pickAndSave(widget.employeeId)),
                ),
              ),
            ),
          ],
        ),
        if (hasPhoto)
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() => service.remove(widget.employeeId)),
            child: Text(l10n.photoRemove),
          ),
      ],
    );
  }
}
