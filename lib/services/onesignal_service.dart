import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:saloon_app/l10n/app_localizations.dart';

class OneSignalService {
  static final OneSignalService _instance = OneSignalService._internal();
  factory OneSignalService() => _instance;
  OneSignalService._internal();

  bool _isInitialized = false;

  void initialize(String appId) {
    if (_isInitialized) return;
    OneSignal.initialize(appId);
    _isInitialized = true;
  }

  void login(String firebaseUid) {
    OneSignal.login(firebaseUid);
  }

  void logout() {
    OneSignal.logout();
  }

  Future<bool> requestPermission() {
    return OneSignal.Notifications.requestPermission(true);
  }

  void setupClickListener(GlobalKey<NavigatorState> navigatorKey) {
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
                style: GoogleFonts.overpass(
                  color: const Color.fromARGB(255, 119, 83, 92),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                AppLocalizations.of(context)!.pushAppointmentRejectedMessage,
                style: GoogleFonts.overpass(
                  color: const Color.fromARGB(255, 119, 83, 92),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppLocalizations.of(context)!.commonOk,
                    style: GoogleFonts.overpass(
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
