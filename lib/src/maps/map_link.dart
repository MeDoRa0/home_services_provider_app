import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a link outside the app, and returns whether it opened. Tests replace
/// it.
final linkOpenerProvider = Provider<Future<bool> Function(Uri link)>(
  (ref) => _openOutside,
);

Future<bool> _openOutside(Uri link) async {
  try {
    return await launchUrl(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}

/// Shows [pin] in the Google Maps app, or in the browser without it.
Uri mapLink(MapPin pin) => Uri.https('www.google.com', '/maps/search/', {
  'api': '1',
  'query': '${pin.lat},${pin.lng}',
});
