import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/l10n/l10n.dart';

typedef CodeScannerBuilder = Widget Function({
  required ValueChanged<String> onScanned,
  required VoidCallback onUnavailable,
});

/// The camera that reads QR codes. Tests replace it.
final codeScannerProvider = Provider<CodeScannerBuilder>(
  (ref) =>
      ({required onScanned, required onUnavailable}) =>
          _CameraScanner(onScanned: onScanned, onUnavailable: onUnavailable),
);

class _CameraScanner extends StatelessWidget {
  const _CameraScanner({required this.onScanned, required this.onUnavailable});

  /// Called again and again while a code is in front of the camera.
  final ValueChanged<String> onScanned;

  /// The app may not use the camera, or the device has none.
  final VoidCallback onUnavailable;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.arrivalCamera,
      child: MobileScanner(
        onDetect: (capture) {
          for (final barcode in capture.barcodes) {
            if (barcode case Barcode(
              format: BarcodeFormat.qrCode,
              :final rawValue?,
            )) {
              onScanned(rawValue);
            }
          }
        },
        errorBuilder: (_, _) {
          // The parent cannot change while this is being built.
          WidgetsBinding.instance.addPostFrameCallback((_) => onUnavailable());
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
