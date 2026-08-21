import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/screens/app_entry.dart';
import 'package:saloon_app/screens/log_screen.dart';
import 'package:saloon_app/services/onesignal_service.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _primary = Color(0xFF7B4D5A);
const Color _cardBg = Color(0xFFF3E0E8);
const Color _cardBorder = Color(0xFFF0C4CA);
const Color _iconBg = Color(0xFFF7E6EE);

class NotificationPermissionScreen extends StatefulWidget {
  const NotificationPermissionScreen({super.key});

  @override
  State<NotificationPermissionScreen> createState() =>
      _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState
    extends State<NotificationPermissionScreen> {
  bool _requesting = false;

  Future<void> _requestNotifications() async {
    setState(() => _requesting = true);

    try {
      final result = await OneSignalService().requestPermission();
      if (result == NotificationPermissionResult.needsSettings && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.notifPermRequestFailedSnack,
              style: TextStyle(fontFamily: 'Raleway', fontSize: 13.sp),
            ),
            backgroundColor: _primary,
          ),
        );
      }
    } catch (e) {
      debugPrint('Failed to request notification permission: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.notifPermRequestFailedSnack,
              style: TextStyle(fontFamily: 'Raleway', fontSize: 13.sp),
            ),
            backgroundColor: _primary,
          ),
        );
      }
    }

    if (!mounted) return;
    setState(() => _requesting = false);
    _goToNextScreen();
  }

  Future<void> _goToNextScreen() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('seenOnboarding', true);
    debugPrint('Saved: ${prefs.getBool('seenOnboarding')}');
    if (!mounted) return;

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const AppEntry()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _primary),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 30),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 8, child: SizedBox()),

                Center(
                  child: Container(
                    width: 96.w,
                    height: 96.w,
                    decoration: BoxDecoration(
                      color: _iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_active_rounded,
                      size: 42.r,
                      color: _primary,
                    ),
                  ),
                ),

                Expanded(flex: 20, child: SizedBox()),

                Text(
                  AppLocalizations.of(context)!.notifPermTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'RocknRollOne', 
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),

                Expanded(flex: 10, child: SizedBox()),

                Text(
                  AppLocalizations.of(context)!.notifPermSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Raleway', 
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                    color: _primary.withOpacity(0.75),
                  ),
                ),

                Expanded(flex: 26, child: SizedBox()),

                _FeatureRow(
                  icon: Icons.event_available_rounded,
                  title: AppLocalizations.of(context)!.notifPermFeatureApprovedTitle,
                  subtitle: AppLocalizations.of(context)!.notifPermFeatureApprovedSubtitle,
                ),
                Expanded(flex: 12, child: SizedBox()),
                _FeatureRow(
                  icon: Icons.schedule_rounded,
                  title: AppLocalizations.of(context)!.notifPermFeatureRescheduleTitle,
                  subtitle: AppLocalizations.of(context)!.notifPermFeatureRescheduleSubtitle,
                ),
                Expanded(flex: 12, child: SizedBox()),
                _FeatureRow(
                  icon: Icons.notifications_none_rounded,
                  title: AppLocalizations.of(context)!.notifPermFeatureRemindersTitle,
                  subtitle: AppLocalizations.of(context)!.notifPermFeatureRemindersSubtitle,
                ),

                Expanded(flex: 28, child: SizedBox()),

                SizedBox(
                  width: double.infinity,
                  height: 54.h,
                  child: ElevatedButton(
                    onPressed: _requesting ? null : _requestNotifications,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shadowColor: _primary.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: _requesting
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.4,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.notifications_rounded, size: 20),
                              SizedBox(width: 8.w),
                              Text(
                                AppLocalizations.of(context)!.notifPermAllowButton,
                                style: TextStyle(fontFamily: 'Raleway', 
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                Expanded(flex: 12, child: SizedBox()),

                SizedBox(
                  width: double.infinity,
                  height: 54.h,
                  child: OutlinedButton(
                    onPressed: _requesting ? null : _goToNextScreen,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primary,
                      side: const BorderSide(color: _cardBorder, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.notifPermMaybeLater,
                      style: TextStyle(fontFamily: 'Raleway', 
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                Expanded(flex: 6, child: SizedBox()),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 14.r,
                      color: _primary.withOpacity(0.6),
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context)!.notifPermPrivacyNote,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Raleway', 
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: _primary.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: const BoxDecoration(
              color: _iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20.r, color: _primary),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontFamily: 'Raleway', 
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: _primary,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  subtitle,
                  style: TextStyle(fontFamily: 'Raleway', 
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: _primary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}