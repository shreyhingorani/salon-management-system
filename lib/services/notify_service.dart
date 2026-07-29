import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

Future<void> notifyBackend({
  required String appointmentId,
  required String action, 
}) async {
  try {
    final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (idToken == null) return;

    await http.post(
      Uri.parse('https://mon-cherie-notify.shrey-dev.workers.dev'), // ← replace once deployed
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idToken': idToken,
        'appointmentId': appointmentId,
        'action': action,
      }),
    );
  } catch (_) {
    // Never let a notification failure block the booking flow.
  }
}