import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/screens/app_entry.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'package:saloon_app/screens/notification_permission_screen.dart';

const Color _primary = Color(0xFF7B4D5A);
const Color _cardBorder = Color(0xFFF0C4CA);

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Column(
              children: [
                const Spacer(flex: 3),

                Image.asset(
                  'assets/app_icon.png',
                  height: 190.h,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: 10.h),

                Text(
                  AppLocalizations.of(context)!.welcomeTagline,
                  style: TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                    color: _primary.withOpacity(0.55),
                  ),
                ),

                const Spacer(flex: 2),

                Text(
                  AppLocalizations.of(context)!.welcomeTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'RocknRollOne',
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),

                SizedBox(height: 12.h),

                Text(
                  AppLocalizations.of(context)!.welcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                    color: _primary.withOpacity(0.75),
                  ),
                ),

                SizedBox(height: 22.h),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 5.r,
                      color: _primary.withOpacity(0.45),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.circle,
                      size: 5.r,
                      color: _primary.withOpacity(0.2),
                    ),
                  ],
                ),

                const Spacer(flex: 3),

                SizedBox(
                  width: double.infinity,
                  height: 54.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const AppEntry()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shadowColor: _primary.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.welcomeGetStarted,
                          style: TextStyle(
                            fontFamily: 'Raleway',
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(Icons.arrow_forward_rounded, size: 23.r),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 32.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
