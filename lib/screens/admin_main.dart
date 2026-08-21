import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:saloon_app/services/onesignal_service.dart';
import 'package:saloon_app/services/settings_launcher.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/screens/admin_layer.dart';
import 'package:saloon_app/screens/main_screen.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminMain extends StatefulWidget {
  const AdminMain({super.key});

  @override
  State<AdminMain> createState() => _AdminMainState();
}

class _AdminMainState extends State<AdminMain> with WidgetsBindingObserver {
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();

    _checkNotificationStatus();

    if (!kIsWeb) {
      OneSignal.Notifications.addPermissionObserver(_onPermissionChanged);
    }

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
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
      setState(() {
        _notificationsEnabled = true;
      });
      return;
    }

    if (result == NotificationPermissionResult.denied) {
      return;
    }

    if (!context.mounted) return;

    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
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
              ? AppLocalizations.of(context)!.adminNotificationBannerMessageWeb
              : AppLocalizations.of(context)!.adminNotificationBannerMessage,
          style: const TextStyle(
            fontFamily: 'Overpass',
            color: Color(0xFF77535C),
          ),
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
              style: const TextStyle(
                fontFamily: 'Overpass',
                color: Color(0xFF77535C),
              ),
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

  void _navigateTo(BuildContext context, String route) {
    Navigator.of(context).pushNamed(route);
  }

  void _openAdminLayer(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AdminLayer()));
  }

  void _openMainScreen(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  Future<void> _signOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          AppLocalizations.of(context)!.adminMainSignOutTitle,
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.adminMainSignOutConfirm,
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
            fontSize: 15.sp,
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppLocalizations.of(context)!.commonCancel,
              style: TextStyle(
                fontFamily: 'Overpass',
                color: const Color.fromARGB(255, 119, 83, 92),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.commonSignOut,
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
    if (shouldSignOut == true) {
      await FirebaseAuth.instance.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final isMacedonian = locale.languageCode == 'mk';
    final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript')
        : TextStyle(fontFamily: 'DancingScript');
    return Scaffold(
      backgroundColor: const Color(0xFFFAE7F8),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.adminMainDashboardTitle,
                  style: dancingFont.copyWith(
                    fontSize: 38.sp,
                    fontWeight: isMacedonian
                        ? FontWeight.w500
                        : FontWeight.bold,
                    color: const Color(0xFF7B4D5A),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  AppLocalizations.of(context)!.adminMainDashboardSubtitle,
                  style: TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 14.sp,
                    color: const Color(0xFF7B4D5A),
                    height: 1.4,
                    fontWeight: isMacedonian
                        ? FontWeight.w500
                        : FontWeight.bold,
                  ),
                ),

                SizedBox(height: 22.h),

                if (!_notificationsEnabled) _buildNotificationBanner(context),

                if (!_notificationsEnabled) SizedBox(height: 12.h),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16.h,
                          crossAxisSpacing: 16.w,
                          childAspectRatio: 0.9,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildDashboardCard(
                              context,
                              title: AppLocalizations.of(
                                context,
                              )!.adminMainRequestsTitle,
                              subtitle: AppLocalizations.of(
                                context,
                              )!.adminMainRequestsSubtitle,
                              icon: Icons.list_alt,
                              onTap: () => _navigateTo(context, '/request'),
                            ),
                            _buildDashboardCard(
                              context,
                              title: AppLocalizations.of(
                                context,
                              )!.adminMainServicesTitle,
                              subtitle: AppLocalizations.of(
                                context,
                              )!.adminMainServicesSubtitle,
                              icon: Icons.design_services,
                              onTap: () => _navigateTo(context, '/services'),
                            ),
                            _buildDashboardCard(
                              context,
                              title: AppLocalizations.of(
                                context,
                              )!.adminMainSettingsTitle,
                              subtitle: AppLocalizations.of(
                                context,
                              )!.adminMainSettingsSubtitle,
                              icon: Icons.settings,
                              onTap: () => _openAdminLayer(context),
                            ),
                            _buildDashboardCard(
                              context,
                              title: AppLocalizations.of(
                                context,
                              )!.adminMainScheduleTitle,
                              subtitle: AppLocalizations.of(
                                context,
                              )!.adminMainScheduleSubtitle,
                              icon: Icons.today,
                              onTap: () => _navigateTo(context, '/schedule'),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),

                        OutlinedButton.icon(
                          onPressed: () => _signOut(context),
                          icon: const Icon(Icons.logout),
                          label: Text(
                            AppLocalizations.of(context)!.commonSignOut,
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFF3E0E8),
                            foregroundColor: const Color(0xFF7B4D5A),
                            side: const BorderSide(color: Color(0xFFF0C4CA)),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.r),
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
        ),
      ),
    );
  }

  Widget _buildNotificationBanner(BuildContext context) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E0E8),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFF0C4CA), width: 0.8.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFF7E6EE),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: const Color(0xFF77535C),
                  size: 20.sp,
                ),
              ),

              SizedBox(width: 11.w),

              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.notificationBannerTitle,
                  style: TextStyle(
                    fontFamily: 'RocknRollOne',
                    fontSize: isMacedonian ? 15.sp : 17.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF77535C),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 8.h),

          Text(
            kIsWeb
                ? AppLocalizations.of(
                    context,
                  )!.adminNotificationBannerMessageWeb
                : AppLocalizations.of(context)!.adminNotificationBannerMessage,
            style: TextStyle(
              fontFamily: 'Raleway',
              fontSize: isMacedonian ? 12.sp : 13.sp,
              height: 1.35,
              color: const Color(0xFF77535C),
            ),
          ),

          SizedBox(height: 8.h),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _handleEnableNotificationsPressed(context),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF77535C),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                AppLocalizations.of(context)!.notificationBannerButton,
                style: TextStyle(
                  fontFamily: 'Overpass',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF3E0E8),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xFFF0C4CA), width: 0.8.w),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF7B4D5A), size: 26.sp),
            SizedBox(height: 16.h),
            Text(
              title,

              style: TextStyle(
                fontFamily: 'RocknRollOne',

                letterSpacing: isMacedonian ? -4 : 0,
                fontSize: isMacedonian ? 16.5.sp : 20.sp,
                color: const Color(0xFF7B4D5A),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Raleway',
                  fontSize: isMacedonian ? 12.sp : 13.sp,
                  color: const Color(0xFF7B4D5A),
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
