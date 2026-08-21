import 'dart:async';

import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:saloon_app/l10n/app_localizations.dart';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class LogScreen extends StatefulWidget {
  final VoidCallback? onAuthenticated;

  const LogScreen({super.key, this.onAuthenticated});
  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  bool googleReady = false;
  @override
  void initState() {
    super.initState();
    _initGoogleSignIn();
  }

  Future<void> _initGoogleSignIn() async {
    if (kIsWeb) {
      if (mounted) {
        setState(() {
          googleReady = true;
        });
      }
      return;
    }

    try {
      await GoogleSignIn.instance.initialize(
        serverClientId:
            '736249923650-cfcum2p53s184q7b044nqao0p99lld5h.apps.googleusercontent.com',
      );

      debugPrint('Google Sign-In initialized successfully.');

      if (mounted) {
        setState(() {
          googleReady = true;
        });
      }
    } catch (e, stackTrace) {
      debugPrint('Google Sign-In initialization error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        setState(() {
          googleReady = false;
        });
      }
    }
  }

  Future<void> _finishFirebaseGoogleSignIn(User user) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'cartMap': {},
        'cart_status': 'open',
        'penaltyPoints': 0,
        'blockedUntil': null,
        'lastPenaltyAt': null,
        'isAdmin': false,
      });
    }
  }

  Future<void> _completeGoogleSignIn(GoogleSignInAccount googleUser) async {
    setState(() => isLoading = true);

    try {
      final idToken = googleUser.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google did not return an ID token.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);

      final userCred = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      final user = userCred.user;

      if (user == null) {
        throw Exception('Firebase did not return a user after Google Sign-In.');
      }

      await _finishFirebaseGoogleSignIn(user);

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'Firebase Google Sign-In error: '
        '${e.code} - ${e.message}',
      );
      handleAuthError(e);
    } catch (e, stackTrace) {
      debugPrint('Google Sign-In failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        showErrors([
          AppLocalizations.of(context)!.authGenericError(e.toString()),
        ]);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      setState(() => isLoading = true);

      try {
        final googleProvider = GoogleAuthProvider();

        final userCred = await FirebaseAuth.instance.signInWithPopup(
          googleProvider,
        );

        final user = userCred.user;

        if (user != null) {
          await _finishFirebaseGoogleSignIn(user);

          if (mounted && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        }
      } on FirebaseAuthException catch (e) {
        debugPrint(
          'Web FirebaseAuthException during signInWithPopup: ${e.code} ${e.message}',
        );
        if (e.code != 'popup-closed-by-user' &&
            e.code != 'cancelled-popup-request') {
          handleAuthError(e);
        }
      } catch (e) {
        showErrors([
          AppLocalizations.of(context)!.authGenericError(e.toString()),
        ]);
      } finally {
        if (mounted) {
          setState(() => isLoading = false);
        }
      }

      return;
    }

    // Android / iOS
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      await _completeGoogleSignIn(googleUser);
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        showErrors([AppLocalizations.of(context)!.authGoogleSignInFailed]);
      }
    }
  }

  Future<void> resetPassword() async {
    if (resetCooldown) {
      showErrors([
        AppLocalizations.of(context)!.authWaitBeforePasswordReset(resetSeconds),
      ]);
      return;
    }
    final e = email.text.trim();
    if (e.isEmpty) {
      showErrors([AppLocalizations.of(context)!.authEnterEmailFirst]);
      return;
    }

    if (!isValidEmail(e)) {
      showErrors([AppLocalizations.of(context)!.authEnterValidEmailPeriod]);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: e)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        if (!mounted) return;

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: const Color(0xFFF3E0E8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.sp),
            ),
            title: Text(
              AppLocalizations.of(context)!.authAccountNotFoundTitle,
              style: TextStyle(
                fontFamily: 'Overpass',
                color: const Color(0xFF77535C),
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              AppLocalizations.of(context)!.authAccountNotFoundMessage,
              style: TextStyle(
                fontFamily: 'Overpass',
                color: const Color(0xFF77535C),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppLocalizations.of(context)!.commonOk,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    color: const Color(0xFF77535C),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );

        return;
      }

      await FirebaseAuth.instance.sendPasswordResetEmail(email: e);
      startResetCooldown();
      if (!mounted) return;

      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFFF3E0E8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.sp),
          ),
          title: Text(
            AppLocalizations.of(context)!.authPasswordResetTitle,
            style: TextStyle(
              fontFamily: 'Overpass',
              color: const Color(0xFF77535C),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            AppLocalizations.of(context)!.authPasswordResetMessage,
            style: TextStyle(
              fontFamily: 'Overpass',
              color: const Color(0xFF77535C),
              fontSize: 14.sp,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppLocalizations.of(context)!.commonOk,
                style: TextStyle(
                  fontFamily: 'Overpass',
                  fontSize: 16.sp,
                  color: const Color(0xFF77535C),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    } on FirebaseAuthException catch (e) {
      handleAuthError(e);
    } catch (e) {
      showErrors([
        AppLocalizations.of(context)!.authGenericError(e.toString()),
      ]);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget loadingOverlay() {
    return AbsorbPointer(
      absorbing: true,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8.sp, sigmaY: 8.sp),
        child: Container(
          alignment: Alignment.center,
          color: Color(0x50F3E0E8),
          child: CircularProgressIndicator(color: Color(0xFF77535C)),
        ),
      ),
    );
  }

  bool isLoading = false;
  bool obscurePassword = true;
  int loginAttempts = 0;
  bool loginLocked = false;

  bool resetCooldown = false;
  int resetSeconds = 60;

  bool verificationCooldown = false;
  int verificationSeconds = 60;
  void startResetCooldown() {
    resetCooldown = true;
    resetSeconds = 60;

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        resetSeconds--;
      });

      if (resetSeconds <= 0) {
        timer.cancel();

        setState(() {
          resetCooldown = false;
        });
      }
    });
  }

  void startVerificationCooldown() {
    verificationCooldown = true;
    verificationSeconds = 60;

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        verificationSeconds--;
      });

      if (verificationSeconds <= 0) {
        timer.cancel();

        setState(() {
          verificationCooldown = false;
        });
      }
    });
  }

  void failedLoginAttempt() {
    loginAttempts++;

    if (loginAttempts >= 5) {
      loginLocked = true;

      Timer(const Duration(seconds: 30), () {
        if (!mounted) return;

        setState(() {
          loginAttempts = 0;
          loginLocked = false;
        });
      });
    }
  }

  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  String selectedValue = 'signin';
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void showErrors(List<String> messages) {
    showDialog(
      context: context,

      builder: (_) => AlertDialog(
        backgroundColor: Color(0xFFF3E0E8),
        alignment: Alignment.center,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          AppLocalizations.of(context)!.authFixFollowing,
          style: TextStyle(
            fontFamily: 'Overpass',
            color: Color.fromARGB(255, 119, 83, 92),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: messages.map((msg) {
            return Padding(
              padding: EdgeInsets.only(bottom: 6.sp),
              child: Text(
                '• $msg',
                style: TextStyle(
                  fontFamily: 'Overpass',
                  fontSize: 18.sp,
                  color: Color.fromARGB(255, 119, 83, 92),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  bool isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  bool validateInputs() {
    final errors = <String>[];
    final n = name.text.trim();
    final e = email.text.trim();
    final p = password.text.trim();
    if (selectedValue == 'signup') {
      if (n.isEmpty) {
        errors.add(AppLocalizations.of(context)!.authNameRequired);
      } else if (n.length > 40) {
        errors.add(AppLocalizations.of(context)!.authNameTooLong);
      }
    }
    if (e.isEmpty) {
      errors.add(AppLocalizations.of(context)!.authEmailRequired);
    } else if (!isValidEmail(e)) {
      errors.add(AppLocalizations.of(context)!.authEnterValidEmail);
    }
    if (p.isEmpty) {
      errors.add(AppLocalizations.of(context)!.authPasswordRequired);
    } else if (p.length < 6) {
      errors.add(AppLocalizations.of(context)!.authPasswordTooShort);
    }
    if (errors.isNotEmpty) {
      showErrors(errors);
      return false;
    }
    return true;
  }

  void handleAuthError(FirebaseAuthException e) {
    final errors = <String>[];
    switch (e.code) {
      case 'email-already-in-use':
        errors.add(AppLocalizations.of(context)!.authErrorEmailInUse);
        break;
      case 'invalid-email':
        errors.add(AppLocalizations.of(context)!.authErrorInvalidEmail);
        break;
      case 'weak-password':
        errors.add(AppLocalizations.of(context)!.authErrorWeakPassword);
        break;
      case 'user-not-found':
        errors.add(AppLocalizations.of(context)!.authErrorUserNotFound);
        break;
      case 'wrong-password':
        errors.add(AppLocalizations.of(context)!.authErrorWrongPassword);
        break;
      case 'user-disabled':
        errors.add(AppLocalizations.of(context)!.authErrorUserDisabled);
        break;
      case 'invalid-credential':
        errors.add(AppLocalizations.of(context)!.authErrorInvalidCredential);
        break;
      default:
        errors.add(AppLocalizations.of(context)!.authErrorGeneric);
    }
    showErrors(errors);
  }

  Future<void> createUser() async {
    if (!validateInputs()) return;
    setState(() => isLoading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
      await cred.user!.sendEmailVerification();
      final uid = cred.user!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': name.text.trim(),
        'email': email.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'cartMap': {},
        'cart_status': 'open',
        'penaltyPoints': 0,
        'blockedUntil': null,
        'lastPenaltyAt': null,
        'verificationSentAt': FieldValue.serverTimestamp(),
        'isAdmin': false,
      });
      // No dialog, no navigation here. AppEntry will already be swapping
      // to VerifyEmailScreen the moment createUserWithEmailAndPassword
      // resolved — that screen is the confirmation.
    } on FirebaseAuthException catch (e) {
      handleAuthError(e);
    } catch (e) {
      showErrors([
        AppLocalizations.of(context)!.authGenericError(e.toString()),
      ]);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget verificationSentDialog() {
    return AlertDialog(
      backgroundColor: const Color(0xFFF3E0E8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.sp)),
      title: Text(
        AppLocalizations.of(context)!.authVerifyYourEmailTitle,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Overpass',
          fontSize: 24.sp,
          color: const Color(0xFF77535C),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        AppLocalizations.of(context)!.authVerificationSentMessage,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Overpass',
          fontSize: 17.sp,
          color: const Color(0xFF77535C),
          height: 1.55,
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () async {
            setState(() {
              selectedValue = 'signin';
              name.clear();
            });

            Navigator.pop(context);

            await FirebaseAuth.instance.signOut();
          },
          child: Text(
            AppLocalizations.of(context)!.commonOk,
            style: TextStyle(
              fontFamily: 'Overpass',
              fontSize: 18.sp,
              color: const Color(0xFF77535C),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget emailNotVerifiedDialog() {
    return AlertDialog(
      backgroundColor: const Color(0xFFF3E0E8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.sp)),
      title: Text(
        AppLocalizations.of(context)!.authEmailNotVerifiedTitle,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Overpass',
          fontSize: 24.sp,
          color: const Color(0xFF77535C),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        AppLocalizations.of(context)!.authEmailNotVerifiedMessage,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Overpass',
          fontSize: 17.sp,
          color: const Color(0xFF77535C),
          height: 1.55,
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        TextButton(
          onPressed: () async {
            if (verificationCooldown) {
              showErrors([
                AppLocalizations.of(
                  context,
                )!.authWaitBeforeVerificationEmail(verificationSeconds),
              ]);
              return;
            }
            final user = FirebaseAuth.instance.currentUser!;

            await user.sendEmailVerification();
            startVerificationCooldown();
            await FirebaseAuth.instance.signOut();

            if (!mounted) return;

            Navigator.pop(context);

            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => verificationSentDialog(),
            );
          },
          child: Text(
            AppLocalizations.of(context)!.authResendEmail,
            style: TextStyle(
              fontFamily: 'Overpass',
              fontSize: 17.sp,
              color: const Color(0xFF77535C),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        TextButton(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();

            if (!mounted) return;

            Navigator.pop(context);
          },
          child: Text(
            AppLocalizations.of(context)!.commonCancel,
            style: TextStyle(
              fontFamily: 'Overpass',
              fontSize: 17.sp,
              color: const Color(0xFF77535C),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _finishLoginNavigation() async {
    if (!mounted) return;

    // Give FirebaseAuth's authStateChanges listener one event loop turn
    // to update AppEntry before closing this login route.
    await Future<void>.delayed(Duration.zero);

    if (!mounted) return;

    widget.onAuthenticated?.call();
  }

  Future<void> signInUser() async {
    if (!validateInputs()) return;

    if (loginLocked) {
      showErrors([AppLocalizations.of(context)!.authTooManyAttempts]);
      return;
    }

    setState(() => isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );

      loginAttempts = 0;

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (e) {
      failedLoginAttempt();
      handleAuthError(e);
    } catch (e) {
      showErrors([
        AppLocalizations.of(context)!.authGenericError(e.toString()),
      ]);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final screenHeight = MediaQuery.of(context).size.height;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7E6EE), Color(0xFFEFD6E0)],
        ),
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFFE7D2E3),
        body: Stack(
          children: [
            Positioned.fill(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Transform.scale(
                      scale: 1,
                      child: Opacity(
                        opacity: 0.45,
                        child: Image.asset(
                          'assets/log_pic.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: screenHeight * 0.65,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0x00E7D2E3),
                            const Color(0xCCF3E0E8),
                          ],
                          stops: const [0.35, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.34),
                  Text(
                    'Mon Chérie',
                    style: TextStyle(
                      fontFamily: 'Merriweather',
                      fontSize: 36.sp,
                      letterSpacing: 1.2,
                      color: const Color(0xEB4A2E36),
                      fontWeight: FontWeight.bold,
                    ),
                  ), // unchanged
                  SizedBox(height: 4.h),
                  Text(
                    AppLocalizations.of(context)!.brandTagline,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      fontSize: 11.sp,
                      letterSpacing: 3,
                      color: const Color(0xFF77535C).withOpacity(0.75),
                      fontWeight: FontWeight.w600,
                    ),
                  ), // unchanged
                  SizedBox(height: 28.h),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: screenHeight * 0.60,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(50.r),
                            topRight: Radius.circular(50.r),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: SingleChildScrollView(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 22.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7D2E3),

                                image: DecorationImage(
                                  colorFilter: ColorFilter.mode(
                                    Color.fromARGB(255, 220, 187, 195),
                                    BlendMode.overlay,
                                  ),
                                  image: AssetImage('assets/flowers.jpg'),
                                  fit: BoxFit.cover,
                                  opacity: 0.3,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 20.h,
                                    ),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: SegmentedButton<String>(
                                        expandedInsets: EdgeInsets.zero,
                                        segments: [
                                          ButtonSegment<String>(
                                            value: 'signin',
                                            label: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.authSignIn,
                                              maxLines: 1,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                fontSize: isMacedonian
                                                    ? 17.sp
                                                    : 25.sp,
                                              ),
                                            ),
                                          ),
                                          ButtonSegment<String>(
                                            value: 'signup',
                                            label: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.authSignUp,
                                              maxLines: 1,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                fontSize: isMacedonian
                                                    ? 17.sp
                                                    : 25.sp,
                                              ),
                                            ),
                                          ),
                                        ],
                                        selected: {selectedValue},
                                        onSelectionChanged: (newSelection) {
                                          setState(() {
                                            selectedValue = newSelection.first;
                                          });
                                        },
                                        style:
                                            SegmentedButton.styleFrom(
                                              side: BorderSide.none,
                                            ).copyWith(
                                              foregroundColor:
                                                  WidgetStateColor.resolveWith((
                                                    states,
                                                  ) {
                                                    return states.contains(
                                                          WidgetState.selected,
                                                        )
                                                        ? const Color(
                                                            0xDEFFFFFF,
                                                          )
                                                        : const Color(
                                                            0xFF77535C,
                                                          );
                                                  }),
                                              backgroundColor:
                                                  WidgetStateColor.resolveWith((
                                                    states,
                                                  ) {
                                                    return states.contains(
                                                          WidgetState.selected,
                                                        )
                                                        ? const Color(
                                                            0xFF77535C,
                                                          )
                                                        : const Color(
                                                            0xFFF3E0E8,
                                                          );
                                                  }),
                                            ),
                                      ),
                                    ),
                                  ),
                                  selectedValue == 'signup'
                                      ? TextField(
                                          controller: name,
                                          decoration: InputDecoration(
                                            hintStyle: TextStyle(
                                              fontFamily: 'Overpass',
                                              fontSize: 12.sp,
                                              color: Color.fromARGB(
                                                255,
                                                119,
                                                83,
                                                92,
                                              ),
                                            ),
                                            filled: true,
                                            fillColor: const Color(0xCCFFFFFF),
                                            hintText: AppLocalizations.of(
                                              context,
                                            )!.authEnterYourName,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30.r),
                                              borderSide: BorderSide.none,
                                            ),
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  vertical: 15.h,
                                                  horizontal: 20.w,
                                                ),
                                          ),
                                          style: TextStyle(
                                            fontFamily: 'Overpass',
                                            fontSize: 12.sp,
                                            color: Color.fromARGB(
                                              255,
                                              119,
                                              83,
                                              92,
                                            ),
                                          ),
                                        )
                                      : SizedBox(height: 0, width: 0),
                                  SizedBox(height: 10.sp),
                                  TextField(
                                    controller: email,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: const Color(0xCCFFFFFF),
                                      hintText: AppLocalizations.of(
                                        context,
                                      )!.authEmailLabel,
                                      hintStyle: TextStyle(
                                        fontFamily: 'Overpass',
                                        fontSize: 12.sp,
                                        color: Color.fromARGB(255, 119, 83, 92),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          30.r,
                                        ),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 15.h,
                                        horizontal: 20.w,
                                      ),
                                    ),
                                    style: TextStyle(
                                      fontFamily: 'Overpass',
                                      fontSize: 12.sp,
                                      color: Color.fromARGB(255, 119, 83, 92),
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  TextField(
                                    controller: password,
                                    obscureText: obscurePassword,

                                    decoration: InputDecoration(
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          obscurePassword
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                          color: const Color(0xFF77535C),
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            obscurePassword = !obscurePassword;
                                          });
                                        },
                                      ),
                                      filled: true,
                                      hintStyle: TextStyle(
                                        fontFamily: 'Overpass',
                                        fontSize: 12.sp,
                                        color: Color.fromARGB(255, 119, 83, 92),
                                      ),
                                      fillColor: const Color(0xCCFFFFFF),
                                      hintText: selectedValue == 'signup'
                                          ? AppLocalizations.of(
                                              context,
                                            )!.authChooseAPassword
                                          : AppLocalizations.of(
                                              context,
                                            )!.authPasswordLabel,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          30.r,
                                        ),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 15.h,
                                        horizontal: 20.w,
                                      ),
                                    ),
                                    style: TextStyle(
                                      fontFamily: 'Overpass',
                                      fontSize: 12.sp,
                                      color: Color.fromARGB(255, 119, 83, 92),
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  if (selectedValue == 'signin')
                                    TextButton(
                                      onPressed: resetPassword,
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.authForgotPassword,
                                        style: TextStyle(
                                          fontFamily: 'Overpass',
                                          fontSize: 18.sp,
                                          color: Color.fromARGB(
                                            255,
                                            119,
                                            83,
                                            92,
                                          ),
                                        ),
                                      ),
                                    ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 5.h),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shape: CircleBorder(),
                                        backgroundColor: Color(0xFFF3E0E8),
                                      ),
                                      onPressed: () {
                                        if (selectedValue == 'signup') {
                                          createUser();
                                        } else {
                                          signInUser();
                                        }
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.all(3.sp),
                                        child: Icon(
                                          Icons.arrow_forward,
                                          size: 45.sp,
                                          color: Color.fromARGB(
                                            255,
                                            119,
                                            83,
                                            92,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: kIsWeb
                                        ? EdgeInsets.zero
                                        : EdgeInsets.only(
                                            top: 5.h,
                                            bottom: 30.h,
                                          ),
                                    child: Center(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          top: 25.h,
                                          bottom: 30.h,
                                        ),
                                        child: Center(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFFF3E0E8,
                                              ),
                                              minimumSize: Size(230.w, 50.h),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 16.w,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30.r),
                                              ),
                                              elevation: 0,
                                            ),
                                            onPressed: isLoading
                                                ? null
                                                : signInWithGoogle,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                SizedBox(
                                                  height: 22.h,
                                                  child: Image.asset(
                                                    'assets/google_icon.webp',
                                                  ),
                                                ),
                                                SizedBox(width: 12.w),
                                                Flexible(
                                                  child: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.authContinueWithGoogle,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'Overpass',
                                                      fontSize: 15.sp,
                                                      color: const Color(
                                                        0xFF77535C,
                                                      ),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading) loadingOverlay(),
          ],
        ),
      ),
    );
  }
}
