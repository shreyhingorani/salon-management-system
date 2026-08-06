import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/screens/admin_main.dart';
import 'package:saloon_app/screens/cart_screen.dart';
import 'package:saloon_app/screens/findushere.dart';
import 'package:saloon_app/screens/launch_screen.dart';
import 'package:saloon_app/screens/request_list.dart';
import 'package:saloon_app/screens/schedule_screen.dart';
import 'package:saloon_app/screens/services_screen.dart';
import 'package:saloon_app/services/onesignal_service.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'package:saloon_app/responsive_utils.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Size _screenUtilDesignSize() {
  if (!kIsWeb) {
    return const Size(375, 812);
  }

  final views = PlatformDispatcher.instance.views;
  if (views.isEmpty) {
    return const Size(1440, 900);
  }

  final view = views.first;
  final logicalSize = view.physicalSize / view.devicePixelRatio;

  // On web we intentionally use the real browser dimensions as ScreenUtil's
  // design size. Existing values such as 24.w / 18.sp therefore stay close
  // to the literal sizes they had in the original mobile design instead of
  // being multiplied by a 1440px desktop width.
  return logicalSize;
}

Size _resolveDesignSize(BuildContext context) {
  if (!kIsWeb) return const Size(375, 812);

  final size = MediaQuery.sizeOf(context);
  if (size.width < ResponsiveBreakpoints.mobileMax) {
    // Narrow browser window — behave exactly like the native Android app:
    // fixed reference size, ScreenUtil scales proportionally same as it
    // would on a real phone.
    return const Size(375, 812);
  }

  // Wide window — content is capped inside the fixed-width frame anyway,
  // so match design size to the *live* window size every build (not a
  // one-time snapshot) to keep literal pixel values without extra scaling.
  return size;
}

Widget _webFrame(Widget child) {
  if (!kIsWeb) return child;

  return AppBackground(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: child,
        ),
      ),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb) {
    OneSignalService().initialize('0f90234d-522e-431b-a0d0-3a38b9a4ae32');
    OneSignalService().setupClickListener(navigatorKey);

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Color(0xFFE7D2E3),
      statusBarColor: Colors.transparent,
    ),
  );

  runApp(
    Builder(
      builder: (context) {
        return ScreenUtilInit(
          designSize: _resolveDesignSize(context),
          minTextAdapt: true,
          splitScreenMode: true,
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
              builder: (context, navigatorChild) {
                if (navigatorChild == null) {
                  return const SizedBox.shrink();
                }
                return _webFrame(navigatorChild);
              },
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
        );
      },
    ),
  );
}
