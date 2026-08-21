import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

/// Opens the OS notification settings screen for this app.
/// Uses a hand-rolled MethodChannel instead of a third-party plugin,
/// so there's nothing here that can trigger Swift Package Manager issues.
class SettingsLauncher {
  static const MethodChannel _channel = MethodChannel(
    'app.settings/notifications',
  );

  static Future<void> openNotificationSettings() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('openNotificationSettings');
    } catch (_) {
      // No-op if the native side isn't wired up for some reason —
      // fails silently rather than crashing the dialog flow.
    }
  }
}