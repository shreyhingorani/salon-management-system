import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saloon_app/services/onesignal_web_stub.dart'
    if (dart.library.js_interop) 'package:saloon_app/services/onesignal_web.dart';

enum NotificationPermissionResult { granted, denied, needsSettings }

class OneSignalService {
  static final OneSignalService _instance = OneSignalService._internal();
  factory OneSignalService() => _instance;
  OneSignalService._internal();

  bool _isInitialized = false;

  static const _kHasRequestedPermissionKey =
      'onesignal_has_requested_permission';

  void initialize(String appId) {
    if (kIsWeb) return;
    if (_isInitialized) return;

    OneSignal.initialize(appId);
    _isInitialized = true;
  }

  Future<void> login(String firebaseUid) async {
    if (kIsWeb) {
      webOneSignalLogin(firebaseUid);
      return;
    }

    await OneSignal.login(firebaseUid);
  }

  void logout() {
    if (kIsWeb) {
      webOneSignalLogout();
      return;
    }

    OneSignal.logout();
  }

  /// Live check of whether push notifications are currently allowed.
  /// Safe to call any time — always reflects the current OS/browser state.
  Future<bool> notificationsPermissionGranted() async {
    if (kIsWeb) return webOneSignalNotificationsPermission();
    return OneSignal.Notifications.permission;
  }

  Future<NotificationPermissionResult> requestPermission() async {
    if (kIsWeb) {
      // Already granted — nothing to do.
      if (await webOneSignalNotificationsPermission()) {
        return NotificationPermissionResult.granted;
      }

      // Browsers permanently suppress their own prompt after the first
      // denial, same rule as native. Track it ourselves so a second tap
      // shows "check your browser settings" instead of silently doing
      // nothing.
      final prefs = await SharedPreferences.getInstance();
      final alreadyAsked = prefs.getBool(_kHasRequestedPermissionKey) ?? false;
      if (alreadyAsked) {
        return NotificationPermissionResult.needsSettings;
      }

      final granted = await webOneSignalRequestPermission();
      await prefs.setBool(_kHasRequestedPermissionKey, true);

      return granted
          ? NotificationPermissionResult.granted
          : NotificationPermissionResult.denied;
    }

    // Always re-check the live OS state first — don't trust a cached value.
    if (OneSignal.Notifications.permission) {
      if (OneSignal.User.pushSubscription.optedIn != true) {
        OneSignal.User.pushSubscription.optIn();
      }
      return NotificationPermissionResult.granted;
    }

    // OneSignal's own canRequestPermission() isn't available on this SDK
    // version (and is known to be unreliable where it is), so we track
    // "have we already shown the native dialog once" ourselves. Android
    // and iOS both stop showing the native prompt after the first denial,
    // so a second call would silently do nothing anyway — better to send
    // the user to Settings explicitly at that point.
    final prefs = await SharedPreferences.getInstance();
    final alreadyAsked = prefs.getBool(_kHasRequestedPermissionKey) ?? false;

    if (alreadyAsked) {
      return NotificationPermissionResult.needsSettings;
    }

    final granted = await OneSignal.Notifications.requestPermission(false);
    await prefs.setBool(_kHasRequestedPermissionKey, true);

    if (granted) {
      OneSignal.User.pushSubscription.optIn();
      return NotificationPermissionResult.granted;
    }
    return NotificationPermissionResult.denied;
  }

  void setupClickListener(GlobalKey<NavigatorState> navigatorKey) {
    if (kIsWeb) return;
    OneSignal.Notifications.addClickListener((event) {
      final data = event.notification.additionalData;
      final type = data?['type'] as String?;
      if (type == null) return;

      switch (type) {
        case 'created':
          navigatorKey.currentState?.pushNamed('/request');
          break;
        case 'cancelled':
          navigatorKey.currentState?.pushNamed(
            '/request',
            arguments: {'section': 'records', 'status': 'cancelled'},
          );
          break;
        case 'approved':
        case 'rescheduling':
          navigatorKey.currentState?.pushNamed('/cart');
          break;
        case 'rejected':
          final context = navigatorKey.currentContext;
          if (context == null) return;
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFFF3E0E8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                AppLocalizations.of(context)!.pushAppointmentUpdateTitle,
                style: TextStyle(
                  fontFamily: 'Overpass',
                  color: const Color.fromARGB(255, 119, 83, 92),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                AppLocalizations.of(context)!.pushAppointmentRejectedMessage,
                style: TextStyle(
                  fontFamily: 'Overpass',
                  color: const Color.fromARGB(255, 119, 83, 92),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppLocalizations.of(context)!.commonOk,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      color: const Color.fromARGB(255, 119, 83, 92),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
          break;
      }
    });
  }
}