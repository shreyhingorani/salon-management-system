import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/widgets/app_background.dart';

/// Routed destination (not a dialog) shown by AppEntry whenever the signed-in
/// user's email isn't verified yet. It's styled to look like the app's
/// existing AlertDialogs, but lives as a real screen so it can never be
/// skipped by a router rebuild disposing the widget that would've shown it.
class VerifyEmailScreen extends StatefulWidget {
  final User user;
  final VoidCallback onRecheck;

  const VerifyEmailScreen({
    super.key,
    required this.user,
    required this.onRecheck,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _busy = false;
  bool _resendCooldown = false;
  int _resendSeconds = 60;
  Widget notVerifiedYetDialog() {
  return AlertDialog(
    backgroundColor: const Color(0xFFF3E0E8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20.sp),
    ),
    title: Text(
      AppLocalizations.of(context)!.verifyEmailStillNotVerifiedTitle,
      textAlign: TextAlign.center,
      style: TextStyle(fontFamily: 'Overpass', 
        fontSize: 24.sp,
        color: const Color(0xFF77535C),
        fontWeight: FontWeight.bold,
      ),
    ),
    content: Text(
      AppLocalizations.of(context)!.verifyEmailStillNotVerifiedMessage,
      textAlign: TextAlign.center,
      style: TextStyle(fontFamily: 'Overpass', 
        fontSize: 17.sp,
        color: const Color(0xFF77535C),
        height: 1.55,
      ),
    ),
    actionsAlignment: MainAxisAlignment.center,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(
          AppLocalizations.of(context)!.commonOk,
          style: TextStyle(fontFamily: 'Overpass', 
            fontSize: 18.sp,
            color: const Color(0xFF77535C),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  );
}
  Future<void> _resend() async {
    if (_resendCooldown) return;
    setState(() => _busy = true);
    try {
      await widget.user.sendEmailVerification();
      _startCooldown();
    } catch (_) {
      // Non-fatal — user can just try again after the cooldown.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _startCooldown() {
    setState(() {
      _resendCooldown = true;
      _resendSeconds = 60;
    });
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _resendSeconds--);
      if (_resendSeconds <= 0) {
        setState(() => _resendCooldown = false);
        return false;
      }
      return true;
    });
  }

  Future<void> _checkAgain() async {
  setState(() => _busy = true);

  try {
    await widget.user.reload();

    final freshUser = FirebaseAuth.instance.currentUser!;

    if (freshUser.emailVerified) {
      widget.onRecheck();
      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => notVerifiedYetDialog(),
    );
  } finally {
    if (mounted) {
      setState(() => _busy = false);
    }
  }
}

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 26.w,
                  vertical: 30.h,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E0E8),
                  borderRadius: BorderRadius.circular(20.sp),
                  image: DecorationImage(
                    colorFilter: ColorFilter.mode(
                      const Color.fromARGB(255, 220, 187, 195),
                      BlendMode.overlay,
                    ),
                    image: const AssetImage('assets/flowers.jpg'),
                    fit: BoxFit.cover,
                    opacity: 0.3,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.authVerifyYourEmailTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'Overpass', 
                        fontSize: 24.sp,
                        color: const Color(0xFF77535C),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      AppLocalizations.of(context)!.verifyEmailLinkMessage(
                        widget.user.email ?? '',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'Overpass', 
                        fontSize: 17.sp,
                        color: const Color(0xFF77535C),
                        height: 1.55,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    if (_busy)
                      const CircularProgressIndicator(
                        color: Color(0xFF77535C),
                      ),
                    if (!_busy) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF77535C),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                          ),
                          onPressed: _checkAgain,
                          child: Text(
                            AppLocalizations.of(context)!.verifyEmailIveVerified,
                            style: TextStyle(fontFamily: 'Overpass', 
                              fontSize: 18.sp,
                              color: const Color(0xDEFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      TextButton(
                        onPressed: _resendCooldown ? null : _resend,
                        child: Text(
                          _resendCooldown
                              ? AppLocalizations.of(context)!.verifyEmailResendIn(_resendSeconds)
                              : AppLocalizations.of(context)!.authResendEmail,
                          style: TextStyle(fontFamily: 'Overpass', 
                            fontSize: 17.sp,
                            color: const Color(0xFF77535C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _signOut,
                        child: Text(
                          AppLocalizations.of(context)!.commonCancel,
                          style: TextStyle(fontFamily: 'Overpass', 
                            fontSize: 17.sp,
                            color: const Color(0xFF77535C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}