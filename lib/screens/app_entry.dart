import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:saloon_app/screens/admin_main.dart';
import 'package:saloon_app/screens/log_screen.dart';
import 'package:saloon_app/screens/main_screen.dart';
import 'package:saloon_app/screens/verify_email_screen.dart';
import 'package:saloon_app/services/onesignal_service.dart';

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  Future<void> _ensureAdminSettingsExist() async {
    final settingsRef = FirebaseFirestore.instance
        .collection('admin')
        .doc('settings');

    final doc = await settingsRef.get();

    if (doc.exists) return;

    await settingsRef.set({
      'initialTime': '09:00',
      'finalTime': '18:00',
      'maxInFutureDays': 30,
      // Use 1..7 (DateTime.weekday) for workingDays for consistency with admin UI.
      'workingDays': [1, 2, 3, 4, 5],
      'offDays': <String>[],
      'popularServices': <Map<String, dynamic>>[],
      'locationLat': null,
      'locationLng': null,
      'phoneNumber': '',
      'whatsappNumber': '',
      'instagramHandle': '',
    });
  }

  late final StreamSubscription<User?> _authSub;

  User? _user;
  bool _resolving = true;
  bool _isAdmin = false;

  // Tracks whether we've ever seen a signed-in user this session. Needed to
  // tell "genuine sign-out" apart from "guest cold boot, never logged in" —
  // both arrive as user == null from authStateChanges(), but only the first
  // one should trigger OneSignal.logout(). Calling logout() on every guest
  // page load was resetting the push subscription identity constantly.
  bool _hasHadSignedInUser = false;

  @override
  void initState() {
    super.initState();
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_onAuthChanged);
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      if (_hasHadSignedInUser) {
        OneSignalService().logout();
        _hasHadSignedInUser = false;
      }
      if (!mounted) return;
      setState(() {
        _user = null;
        _resolving = false;
      });
      return;
    }

    if (mounted) {
      setState(() {
        _user = user;
        _resolving = true;
      });
    }

    final freshUser = FirebaseAuth.instance.currentUser;
    if (freshUser == null) return;
    if (!freshUser.emailVerified) {
      if (!mounted) return;
      setState(() {
        _user = freshUser;
        _isAdmin = false;
        _resolving = false;
      });
      return;
    }

    _hasHadSignedInUser = true;
    unawaited(
      OneSignalService().login(freshUser.uid).catchError((error, stackTrace) {
        debugPrint('OneSignal login failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }),
    );
    await _ensureAdminSettingsExist();
    bool isAdmin = false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(freshUser.uid)
          .get();
      isAdmin = (doc.data()?['isAdmin'] as bool?) ?? false;
    } catch (_) {
      isAdmin = false;
    }

    if (!mounted) return;
    setState(() {
      _user = freshUser;
      _isAdmin = isAdmin;
      _resolving = false;
    });
  }

  void _recheck() async {
    final current = FirebaseAuth.instance.currentUser;

    if (current == null) return;

    await current.reload();

    _onAuthChanged(FirebaseAuth.instance.currentUser);
  }

  @override
  Widget build(BuildContext context) {
    if (_resolving) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_user == null) {
      return const MainScreen(isGuest: true);
    }

    if (!_user!.emailVerified) {
      return VerifyEmailScreen(user: _user!, onRecheck: _recheck);
    }

    return _isAdmin ? const AdminMain() : const MainScreen(isGuest: false);
  }
}