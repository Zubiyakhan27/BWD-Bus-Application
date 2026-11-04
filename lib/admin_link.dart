import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Where the three admin panels are hosted when the app runs on a phone or
/// emulator. Change this to your own server / hosting address.
///
///  * Android emulator talking to a server on your laptop: http://10.0.2.2:8080
///  * Real phone on the same Wi-Fi as your laptop: http://<laptop-ip>:8080
///  * Hosted online: https://your-site.example
///
/// Start the panels on your laptop with:
///   cd web/admin && python -m http.server 8080
const String kAdminBaseUrl = 'http://10.0.2.2:8080/admin';

/// Admin panel of one transport service: 'tmt', 'kdmt' or 'st'.
Uri adminUrl(String transportId) {
  if (kIsWeb) {
    // Running in Chrome: the panels are served by the same web server
    // (they live in the web/admin folder of the project).
    return Uri.base.resolve('/admin/$transportId/index.html');
  }
  return Uri.parse('$kAdminBaseUrl/$transportId/index.html');
}

const Map<String, String> adminLabel = {
  'en': 'Admin Panel',
  'hi': 'एडमिन पैनल',
  'mr': 'अॅडमिन पॅनेल',
};

Future<void> openAdminPanel(BuildContext context, String transportId) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(
      adminUrl(transportId),
      mode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.inAppBrowserView,
    );
  } catch (_) {
    ok = false;
  }
  if (!ok) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open the admin panel.')),
    );
  }
}
