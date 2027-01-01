import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as image;
import 'package:image_picker/image_picker.dart';

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => DevicePhotoPicker(ImagePicker()),
);

/// Photos from the device as JPEG files small enough to upload. Methods throw
/// only [PhotoFailure], and return null when the provider cancels.
abstract interface class PhotoPicker {
  Future<Uint8List?> fromGallery();

  Future<Uint8List?> fromCamera();
}

/// The photo cannot be read, or the app may not use the camera or the gallery.
class PhotoFailure implements Exception {
  const PhotoFailure();
}

const _maxSide = 1600.0;
const _quality = 80;

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker(this._picker);

  final ImagePicker _picker;

  @override
  Future<Uint8List?> fromGallery() => _pick(ImageSource.gallery);

  @override
  Future<Uint8List?> fromCamera() => _pick(ImageSource.camera);

  Future<Uint8List?> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        requestFullMetadata: false,
      );
      if (file == null) return null;
      return await compute(toJpeg, await file.readAsBytes()) ??
          (throw const PhotoFailure());
    } on PlatformException {
      throw const PhotoFailure();
    }
  }
}

/// [bytes] as a JPEG file, or null when they are not a picture. The device
/// keeps pictures with transparency, such as screenshots, as PNG.
Uint8List? toJpeg(Uint8List bytes) {
  if (bytes.length > 2 && bytes[0] == 0xFF && bytes[1] == 0xD8) return bytes;
  try {
    final picture = image.decodeImage(bytes);
    if (picture == null) return null;
    // JPEG has no transparency, so it is put on white.
    final flat = image.Image(width: picture.width, height: picture.height)
      ..clear(image.ColorRgb8(255, 255, 255));
    image.compositeImage(flat, picture);
    return image.encodeJpg(flat, quality: _quality);
  } on Exception {
    return null;
  }
}
