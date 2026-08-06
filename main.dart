import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:saloon_app/firebase_options.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/screens/admin_main.dart';
import 'package:saloon_app/screens/cart_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:saloon_app/screens/findushere.dart';
import 'package:saloon_app/screens/request_list.dart';
import 'package:saloon_app/screens/schedule_screen.dart';
import 'package:saloon_app/screens/services_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:saloon_app/screens/launch_screen.dart';
import 'package:saloon_app/services/onesignal_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb) {
    OneSignalService().initialize(
      '0f90234d-522e-431b-a0d0-3a38b9a4ae32',
    );
    OneSignalService().setupClickListener(navigatorKey);
  }

  // Keep the existing mobile app portrait-only. Web must be free to use
  // the browser's available laptop/tablet dimensions.
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Color(0xFFE7D2E3),
      statusBarColor: Colors.transparent,
    ),
  );

  runApp(
    Builder(
      builder: (rootContext) {
        final view = View.of(rootContext);
        final realMedia = MediaQueryData.fromView(view);
        final cappedWidth = kIsWeb && realMedia.size.width > 600
            ? 430.0
            : realMedia.size.width;

        return MediaQuery(
          data: realMedia.copyWith(
            size: Size(cappedWidth, realMedia.size.height),
          ),
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            builder: (context, child) {
              return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('mk')],
          routes: {
            '/services': (context) => const ServicesScreen(),
            '/request': (context) {
              final args =
                  ModalRoute.of(context)?.settings.arguments
                      as Map<String, dynamic>?;
              return RequestList(
                initialSection: args?['section'] ?? 'requests',
                initialStatus: args?['status'] ?? 'pending',
              );
            },
            '/admin': (context) => const AdminMain(),
            '/cart': (context) => const CartScreen(),
            '/findus': (context) => const FindUsHere(),
            '/schedule': (context) => const ScheduleScreen(),
          },
                home: child,
              );
            },
            child: const LaunchScreen(),
          ),
        );
      },
    ),
  );
}