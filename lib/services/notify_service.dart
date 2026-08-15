import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

Future<void> notifyBackend({
  required String appointmentId,
  required String action,
}) async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint(
        'Notification skipped: no authenticated Firebase user.',
      );
      return;
    }

    final idToken = await user.getIdToken(true);

    if (idToken == null || idToken.isEmpty) {
      debugPrint(
        'Notification skipped: Firebase ID token unavailable.',
      );
      return;
    }

    final response = await http.post(
      Uri.parse(
        'https://mon-cherie-notify.shrey-dev.workers.dev',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'idToken': idToken,
        'appointmentId': appointmentId,
        'action': action,
      }),
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      debugPrint(
        'Notification backend failed: '
        '${response.statusCode} ${response.body}',
      );
    } else {
      debugPrint(
        'Notification backend succeeded: '
        '$action / $appointmentId',
      );
    }
  } catch (e, stackTrace) {
    debugPrint('Notification backend exception: $e');
    debugPrintStack(stackTrace: stackTrace);
  }
}