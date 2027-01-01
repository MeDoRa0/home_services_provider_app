import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/photo_picker.dart';
import '../l10n/l10n.dart';

/// Asks for the camera or the gallery, and returns the photo or null. A photo
/// that cannot be opened is explained in a snack bar.
Future<Uint8List?> pickPhoto(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final picker = ref.read(photoPickerProvider);
  final useCamera = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.photoFromCamera),
            onTap: () => Navigator.pop(context, true),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoFromGallery),
            onTap: () => Navigator.pop(context, false),
          ),
        ],
      ),
    ),
  );
  if (useCamera == null) return null;
  try {
    return await (useCamera ? picker.fromCamera() : picker.fromGallery());
  } on PhotoFailure {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.photoFailed)));
    }
    return null;
  }
}
