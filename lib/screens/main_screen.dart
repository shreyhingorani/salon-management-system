import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:saloon_app/l10n/app_localizations.dart' show AppLocalizations;
import 'package:saloon_app/screens/log_screen.dart';
import 'package:saloon_app/services/onesignal_service.dart';
import 'package:saloon_app/services/settings_launcher.dart';

import 'package:saloon_app/widgets/app_background.dart';

class MainScreen extends StatefulWidget {
  final bool isGuest;

  const MainScreen({super.key, this.isGuest = false});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  bool _isAdmin = false;
  bool _notificationsEnabled = false;
  Future<void> loadAdminStatus() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _isAdmin = false;
      });
      return;
    }

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;

    setState(() {
      _isAdmin = doc.data()?['isAdmin'] ?? false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadAdminStatus();
    _checkNotificationStatus();
    if (!kIsWeb) {
      OneSignal.Notifications.addPermissionObserver(_onPermissionChanged);
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // OneSignal's cached permission value can go stale after the user
    // toggles notifications from system Settings while the app is
    // backgrounded, so force a fresh read whenever the app comes back.
    if (state == AppLifecycleState.resumed) {
      _checkNotificationStatus();
    }
  }

  Future<void> _checkNotificationStatus() async {
    final enabled = await OneSignalService().notificationsPermissionGranted();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
    });
  }

  void _onPermissionChanged(bool state) {
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = state;
    });
  }

  Future<void> _handleEnableNotificationsPressed(BuildContext context) async {
    final result = await OneSignalService().requestPermission();

    if (!mounted) return;

    if (result == NotificationPermissionResult.granted) {
      setState(() => _notificationsEnabled = true);
      return;
    }

    if (result == NotificationPermissionResult.denied) {
      // User saw the native dialog and tapped Deny — nothing more we can
      // do right now; leave the banner up so they can retry later.
      return;
    }

    // needsSettings: the OS/browser won't show the native prompt anymore.
    // Native platforms get a button that deep-links to Settings; on web
    // there's no such deep link (browsers block it for security), so we
    // just tell the user where to look instead.
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.sp)),
        title: Text(
          AppLocalizations.of(context)!.notificationBannerTitle,
          style: const TextStyle(
            fontFamily: 'Overpass',
            color: Color(0xFF77535C),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          kIsWeb
              ? AppLocalizations.of(context)!.notificationBannerMessageWeb
              : AppLocalizations.of(context)!.notificationBannerMessage,
          style: const TextStyle(fontFamily: 'Overpass', color: Color(0xFF77535C)),
        ),
        actions: [
          if (!kIsWeb)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                SettingsLauncher.openNotificationSettings();
              },
              child: Text(
                AppLocalizations.of(context)!.notificationBannerButton,
                style: const TextStyle(
                  fontFamily: 'Overpass',
                  color: Color(0xFF77535C),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              kIsWeb
                  ? AppLocalizations.of(context)!.commonOk
                  : AppLocalizations.of(context)!.commonCancel,
              style: const TextStyle(fontFamily: 'Overpass', color: Color(0xFF77535C)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      OneSignal.Notifications.removePermissionObserver(_onPermissionChanged);
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _openGalleryImage(BuildContext context, String imageUrl) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: Colors.black.withOpacity(0.1),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              color: Colors.black.withOpacity(0.25),
              alignment: Alignment.center,
              child: Hero(
                tag: imageUrl,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: Image.network(imageUrl, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim, secondaryAnim, child) {
        return FadeTransition(opacity: anim, child: child);
      },
    );
  }

  Widget _buildPopularServiceCard(
    BuildContext context,
    Map<String, dynamic> entry,
    int index,
  ) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final rockFont = isMacedonian
        ? TextStyle(fontFamily: 'Comfortaa', fontWeight: FontWeight.bold)
        : TextStyle(fontFamily: 'RocknRollOne');
    final itemPath = entry['itemPath'] as String?;
    final optionIndex = entry['optionIndex'] as int?;

    if (itemPath == null || itemPath.isEmpty) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.doc(itemPath).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            width: 160.w,
            height: 90.h,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final item = snapshot.data!.data() as Map<String, dynamic>?;
        final itemName = item?['name']?.toString() ?? 'Service';
        final options = item?['options'] as List<dynamic>?;
        final optionData =
            (optionIndex != null &&
                options != null &&
                optionIndex < options.length)
            ? options[optionIndex] as Map<String, dynamic>?
            : null;
        final resolvedPrice = optionData != null
            ? optionData['price']
            : item?['price'];
        final optionLabel = optionData?['key']?.toString();
        final displayName = optionLabel == null || optionLabel.isEmpty
            ? itemName
            : '$itemName • $optionLabel';

        return SizedBox(
          width: 160.w,
          child: ElevatedButton(
            onPressed: () async {
              final uid = FirebaseAuth.instance.currentUser?.uid;

              if (uid == null) {
                showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: const Color(0xFFF3E0E8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.sp),
                    ),
                    title: Text(
                      AppLocalizations.of(context)!.guestSignInTitle,
                      style: const TextStyle(
                        fontFamily: 'Overpass',
                        color: Color(0xFF77535C),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    content: Text(
                      AppLocalizations.of(context)!.guestSignInMessage,
                      style: const TextStyle(
                        fontFamily: 'Overpass',
                        color: Color(0xFF77535C),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const LogScreen(),
                            ),
                          );
                        },
                        child: Text(
                          AppLocalizations.of(context)!.guestBannerSignIn,
                          style: const TextStyle(
                            fontFamily: 'Overpass',
                            color: Color(0xFF77535C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          AppLocalizations.of(context)!.commonCancel,
                          style: const TextStyle(
                            fontFamily: 'Overpass',
                            color: Color(0xFF77535C),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                return;
              }

              final activeBookingQuery = await FirebaseFirestore.instance
                  .collection('appointments')
                  .where('userId', isEqualTo: uid)
                  .where(
                    'status',
                    whereIn: ['pending', 'approved', 'rescheduling'],
                  )
                  .limit(1)
                  .get();

              if (activeBookingQuery.docs.isNotEmpty) {
                if (!context.mounted) {
                  return;
                }
                showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: const Color(0xFFF3E0E8),
                    alignment: Alignment.center,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.sp),
                    ),
                    title: Text(
                      AppLocalizations.of(
                        context,
                      )!.mainAlreadyHaveAppointmentTitle,
                      style: TextStyle(
                        fontFamily: 'Overpass',
                        color: const Color.fromARGB(255, 119, 83, 92),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    content: Text(
                      AppLocalizations.of(
                        context,
                      )!.mainAlreadyHaveAppointmentMessage,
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
                return;
              }

              final itemId = itemPath.split('/').last;
              final cartKey = '$itemId::selected';

              final userSnapshot = await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .get();
              final userData = userSnapshot.data();
              final currentCartMap =
                  (userData?['cartMap'] as Map<String, dynamic>?) ?? {};
              final alreadyInCart = currentCartMap.containsKey(cartKey);

              if (!alreadyInCart) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .update({
                      'cartMap.$cartKey': {
                        'itemPath': itemPath,
                        'optionIndex': optionIndex,
                      },
                    });
              }

              if (!context.mounted) {
                return;
              }

              final dialogFuture = showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => AlertDialog(
                  backgroundColor: const Color(0xFFFAE7F8),
                  alignment: Alignment.bottomCenter,
                  content: Text(
                    alreadyInCart
                        ? AppLocalizations.of(context)!.mainServiceAlreadyInCart
                        : AppLocalizations.of(context)!.mainServiceAddedToCart,
                    textAlign: TextAlign.center,
                    style: rockFont.copyWith(
                      fontSize: 20.sp,
                      color: const Color.fromARGB(255, 119, 83, 92),
                    ),
                  ),
                ),
              );

              await Future.delayed(const Duration(milliseconds: 700));
              if (!context.mounted) {
                return;
              }

              Navigator.of(context).pop();
              await dialogFuture;

              if (!context.mounted) {
                return;
              }

              Navigator.of(context).pushNamed('/cart');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF3E0E8),
              elevation: 2,
              shadowColor: const Color.fromARGB(100, 119, 83, 92),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  displayName,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: rockFont.copyWith(
                    fontSize: 15.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(234, 119, 83, 92),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    resolvedPrice?.toString() ?? '',
                    style: rockFont.copyWith(
                      fontSize: 13.sp,
                      color: const Color(0xFFF3E0E8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAccountBanner(BuildContext context) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';

    final titleStyle = TextStyle(
      fontFamily: 'RocknRollOne',
      fontSize: isMacedonian ? 16.sp : 17.sp,
      fontWeight: FontWeight.bold,
      color: const Color(0xFF77535C),
    );

    final bodyStyle = TextStyle(
      fontFamily: 'Raleway',
      fontSize: 13.sp,
      height: 1.4,
      color: const Color(0xFF77535C).withOpacity(0.78),
    );

    if (widget.isGuest) {
      return _AccountBannerCard(
        icon: Icons.person_outline_rounded,
        title: AppLocalizations.of(context)!.guestBannerTitle,
        message: AppLocalizations.of(context)!.guestBannerMessage,
        buttonText: AppLocalizations.of(context)!.guestBannerSignIn,
        titleStyle: titleStyle,
        bodyStyle: bodyStyle,
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const LogScreen()));
        },
      );
    }
    if (_notificationsEnabled) {
      return const SizedBox.shrink();
    }

    return _AccountBannerCard(
      icon: Icons.notifications_active_outlined,
      title: AppLocalizations.of(context)!.notificationBannerTitle,
      message: AppLocalizations.of(context)!.notificationBannerMessage,
      buttonText: AppLocalizations.of(context)!.notificationBannerButton,
      titleStyle: titleStyle,
      bodyStyle: bodyStyle,
      onPressed: () => _handleEnableNotificationsPressed(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final currentUser = FirebaseAuth.instance.currentUser;
    final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript')
        : TextStyle(fontFamily: 'DancingScript');
    final rockFont = isMacedonian
        ? TextStyle(fontFamily: 'Comfortaa')
        : TextStyle(fontFamily: 'RocknRollOne');
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Color(0xFFFAE7F8),
      drawer: Drawer(
        backgroundColor: Color.fromRGBO(250, 231, 248, 1),
        child: AppBackground(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                children: [
                  Opacity(
                    opacity: 0.3,
                    child: Image.asset(
                      'assets/flowers2.jpg',

                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 50.h,
                    left: 20.w,
                    child: Text(
                      AppLocalizations.of(context)!.mainGreetingHey,

                      style: dancingFont.copyWith(
                        color: const Color.fromARGB(255, 119, 83, 92),
                        fontSize: isMacedonian ? 50.sp : 60.sp,
                      ),
                    ),
                  ),
                  if (!widget.isGuest && currentUser != null)
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(currentUser.uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        final data = snapshot.data?.data();

                        final String name = data is Map<String, dynamic>
                            ? data['name']?.toString() ?? ''
                            : '';

                        return Positioned(
                          top: 120.h,
                          left: 40.w,
                          child: Text(
                            name,
                            style: dancingFont.copyWith(
                              color: const Color.fromARGB(255, 119, 83, 92),
                              fontSize: isMacedonian ? 30.sp : 35.sp,
                            ),
                          ),
                        );
                      },
                    )
                  else
                    Positioned(
                      top: 120.h,
                      left: 40.w,
                      child: Text(
                        AppLocalizations.of(context)!.guestBannerTitle,
                        style: dancingFont.copyWith(
                          color: const Color.fromARGB(255, 119, 83, 92),
                          fontSize: isMacedonian ? 22.sp : 25.sp,
                        ),
                      ),
                    ),
                ],
              ),
              Divider(height: 1, color: const Color.fromARGB(255, 119, 83, 92)),
              ListTile(
                leading: Icon(
                  Icons.room_service,
                  size: 26.sp,
                  color: const Color.fromARGB(255, 119, 83, 92),
                ),
                title: Text(
                  AppLocalizations.of(context)!.mainOurServices,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 17.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/services');
                },
              ),

              ListTile(
                leading: Icon(
                  Icons.place,
                  size: 26.sp,
                  color: const Color.fromARGB(255, 119, 83, 92),
                ),
                title: Text(
                  AppLocalizations.of(context)!.mainFindUsHere,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 17.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/findus');
                },
              ),

              Divider(color: const Color.fromARGB(255, 119, 83, 92)),
              if (!widget.isGuest)
                ListTile(
                  leading: Icon(
                    Icons.logout,
                    size: 26.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                  title: Text(
                    AppLocalizations.of(context)!.commonSignOut,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      fontSize: 20.sp,
                      color: const Color.fromARGB(255, 119, 83, 92),
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    FirebaseAuth.instance.signOut();
                  },
                ),
            ],
          ),
        ),
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 0.48.sh,
                    width: 1.sw,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Opacity(
                          opacity: 0.8,
                          child: Image.asset(
                            'assets/front_img.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 0.30.sh,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0x00FAE7F8),
                                  const Color(0xCCF3E0E8),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          top: 35.h,
                          left: 15.w,
                          child: Builder(
                            builder: (ctx) => Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(
                                  0xFFFAE7F8,
                                ).withOpacity(0.55),
                              ),
                              child: IconButton(
                                onPressed: () => Scaffold.of(ctx).openDrawer(),
                                icon: Icon(
                                  Icons.menu,
                                  size: 28.sp,
                                  color: const Color.fromARGB(255, 119, 83, 92),
                                ),
                              ),
                            ),
                          ),
                        ),

                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 20.h,
                              horizontal: 30.w,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Mon Chérie',
                                  style: TextStyle(
                                    fontFamily: 'Merriweather',
                                    fontSize: 34.sp,

                                    color: const Color.fromARGB(
                                      255,
                                      119,
                                      83,
                                      92,
                                    ),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: 10.h,
                                    top: 2.h,
                                  ),
                                  child: SizedBox(
                                    width: 0.68.sw,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 1.h,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.centerRight,
                                                end: Alignment.centerLeft,
                                                colors: [
                                                  Color.fromARGB(
                                                    245,
                                                    178,
                                                    131,
                                                    155,
                                                  ),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 7.w,
                                          height: 7.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color.fromARGB(
                                              255,
                                              199,
                                              145,
                                              155,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            height: 1.h,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.centerLeft,
                                                end: Alignment.centerRight,
                                                colors: [
                                                  Color.fromARGB(
                                                    245,
                                                    178,
                                                    131,
                                                    155,
                                                  ),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 6.h),
                                  child: StreamBuilder<DocumentSnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('admin')
                                        .doc('settings')
                                        .snapshots(),
                                    builder: (context, adminSnap) {
                                      final baseStyle = TextStyle(
                                        fontFamily: 'Overpass',
                                        shadows: [
                                          Shadow(
                                            color: Color(0xFFFAE7F8),
                                            blurRadius: 80.r,
                                            offset: Offset(35.w, 6.h),
                                          ),
                                          Shadow(
                                            color: Color(0xFFFAE7F8),
                                            blurRadius: 80.r,
                                            offset: Offset(35.w, -6.h),
                                          ),
                                          Shadow(
                                            color: Color(0xFFFAE7F8),
                                            blurRadius: 80.r,
                                            offset: Offset(-15.w, 6.h),
                                          ),
                                          Shadow(
                                            color: Color(0xFFFAE7F8),
                                            blurRadius: 80.r,
                                            offset: Offset(-15.w, -6.h),
                                          ),
                                        ],
                                        fontSize: 16.sp,
                                        color: const Color.fromARGB(
                                          255,
                                          119,
                                          83,
                                          92,
                                        ),
                                        fontWeight: FontWeight.w400,
                                      );

                                      if (!adminSnap.hasData) {
                                        return Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.mainBookAppointmentOnline,
                                          textAlign: TextAlign.center,
                                          style: baseStyle,
                                        );
                                      }

                                      final admin =
                                          adminSnap.data!.data()
                                              as Map<String, dynamic>?;
                                      final open =
                                          admin?['initialTime'] as String? ??
                                          AppLocalizations.of(
                                            context,
                                          )!.commonNotSet;
                                      final close =
                                          admin?['finalTime'] as String? ??
                                          AppLocalizations.of(
                                            context,
                                          )!.commonNotSet;

                                      return Row(
                                        spacing: 7.w,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.mainOpenLabel(open),
                                            textAlign: TextAlign.center,
                                            style: baseStyle.copyWith(
                                              fontSize: 16.sp,
                                            ),
                                          ),

                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.mainCloseLabel(close),
                                            textAlign: TextAlign.center,
                                            style: baseStyle.copyWith(
                                              fontSize: 16.sp,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 12.h),
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.of(
                                        context,
                                      ).pushNamed('/services');
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 8.h,
                                        horizontal: 22.w,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Color.fromARGB(255, 119, 83, 92),
                                        borderRadius: BorderRadius.circular(
                                          25.r,
                                        ),
                                        border: Border.all(
                                          color: const Color.fromARGB(
                                            255,
                                            240,
                                            196,
                                            202,
                                          ),
                                          width: 1.w,
                                        ),
                                      ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.mainBookYourAppointment,
                                        style: rockFont.copyWith(
                                          fontSize: 19.sp,
                                          color: const Color(0xFFF3E0E8),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  _buildAccountBanner(context),
                  Divider(
                    height: 1.h,
                    color: Color.fromARGB(245, 178, 131, 155),
                  ),

                  Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 50.w,
                          vertical: 20.h,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Container(
                                height: 1.h,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerRight,
                                    end: Alignment.centerLeft,
                                    colors: [
                                      Color.fromARGB(245, 178, 131, 155),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 15.sp),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                )!.mainPopularServices,
                                style: TextStyle(
                                  fontFamily: 'Overpass',
                                  fontSize: 20.sp,
                                  color: const Color.fromARGB(255, 119, 83, 92),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1.h,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color.fromARGB(245, 178, 131, 155),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('admin')
                            .doc('settings')
                            .snapshots(),
                        builder: (context, adminSnapshot) {
                          if (!adminSnapshot.hasData) {
                            return const SizedBox.shrink();
                          }

                          final admin =
                              adminSnapshot.data!.data()
                                  as Map<String, dynamic>?;
                          final popular = List.from(
                            admin?['popularServices'] ?? [],
                          );
                          final entries = popular
                              .whereType<Map<String, dynamic>>()
                              .toList();

                          if (entries.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12.w,
                            runSpacing: 12.h,
                            children: List.generate(entries.length, (index) {
                              final entry = entries[index];
                              return _buildPopularServiceCard(
                                context,
                                entry,
                                index,
                              );
                            }),
                          );
                        },
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 15.h),
                        child: Divider(
                          height: 1.h,
                          color: Color.fromARGB(245, 178, 131, 155),
                        ),
                      ),
                    ],
                  ),
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('admin')
                        .doc('settings')
                        .snapshots(),
                    builder: (context, snap) {
                      if (!snap.hasData) return const SizedBox.shrink();
                      final admin = snap.data!.data() as Map<String, dynamic>?;
                      final gallery = List<String>.from(
                        (admin?['galleryImages'] as List?)?.map(
                              (e) => e.toString(),
                            ) ??
                            [],
                      ).where((url) => url.isNotEmpty).toList();

                      if (gallery.length < 3) return const SizedBox.shrink();

                      return Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 50.w,
                              vertical: 20.h,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 1.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerRight,
                                        end: Alignment.centerLeft,
                                        colors: [
                                          Color.fromARGB(245, 178, 131, 155),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 15.sp,
                                  ),
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.mainGalleryTitle,
                                    style: TextStyle(
                                      fontFamily: 'Overpass',
                                      fontSize: 20.sp,
                                      color: const Color.fromARGB(
                                        255,
                                        119,
                                        83,
                                        92,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 1.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          Color.fromARGB(245, 178, 131, 155),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Row(
                              children: List.generate(3, (i) {
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 5.w,
                                    ),
                                    child: GestureDetector(
                                      onTap: () => _openGalleryImage(
                                        context,
                                        gallery[i],
                                      ),
                                      child: Hero(
                                        tag: gallery[i],
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                          child: Image.network(
                                            gallery[i],
                                            height: 110.h,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          SizedBox(height: 20.h),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountBannerCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String buttonText;
  final TextStyle titleStyle;
  final TextStyle bodyStyle;
  final VoidCallback onPressed;

  const _AccountBannerCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonText,
    required this.titleStyle,
    required this.bodyStyle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 420.w;

          final iconWidget = Container(
            width: 38.w,
            height: 38.w,
            decoration: const BoxDecoration(
              color: Color(0xFFF7E6EE),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF77535C), size: 20.sp),
          );

          final textColumn = Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle.copyWith(fontSize: 15.sp),
                ),
                SizedBox(height: 3.h),
                Text(
                  message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle.copyWith(fontSize: 12.sp, height: 1.25),
                ),
              ],
            ),
          );

          final button = TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              buttonText,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Raleway',
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF77535C),
              ),
            ),
          );

          return Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E0E8),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFF0C4CA), width: 1),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF77535C).withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: isNarrow
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      iconWidget,
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            textColumn,
                            Align(
                              alignment: Alignment.centerRight,
                              child: button,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      iconWidget,
                      SizedBox(width: 10.w),
                      textColumn,
                      SizedBox(width: 8.w),
                      button,
                    ],
                  ),
          );
        },
      ),
    );
  }
}