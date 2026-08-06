import 'package:flutter/material.dart';

/// Shared breakpoints for the web/responsive pass.
///
/// Mobile keeps the existing phone UI.
/// Tablet/desktop screens can opt into constrained content widths instead of
/// allowing phone-sized ScreenUtil values to stretch across the whole browser.
class ResponsiveBreakpoints {
  static const double mobileMax = 600;
  static const double desktopMin = 1000;
}

enum DeviceType { mobile, tablet, desktop }

class ResponsiveHelper {
  final BuildContext context;

  ResponsiveHelper(this.context);

  Size get screenSize => MediaQuery.sizeOf(context);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  DeviceType get deviceType {
    if (screenWidth < ResponsiveBreakpoints.mobileMax) {
      return DeviceType.mobile;
    }
    if (screenWidth < ResponsiveBreakpoints.desktopMin) {
      return DeviceType.tablet;
    }
    return DeviceType.desktop;
  }

  bool get isMobile => deviceType == DeviceType.mobile;
  bool get isTablet => deviceType == DeviceType.tablet;
  bool get isDesktop => deviceType == DeviceType.desktop;
  bool get isLargeScreen => !isMobile;

  /// Default width for customer-facing phone-style screens on larger displays.
  /// This deliberately does NOT stretch the phone UI across a laptop.
  double get customerContentWidth {
    if (isMobile) return screenWidth;
    if (isTablet) return 560;
    return 620;
  }

  /// Admin screens are allowed to use substantially more horizontal space.
  double get adminContentWidth {
    if (isMobile) return screenWidth;
    if (isTablet) return 900;
    return 1200;
  }

  double get pageHorizontalPadding {
    if (isMobile) return 16;
    if (isTablet) return 24;
    return 32;
  }

  double get pageVerticalPadding {
    if (isMobile) return 12;
    if (isTablet) return 20;
    return 24;
  }

  int get gridColumns {
    if (isMobile) return 2;
    if (isTablet) return 3;
    return 4;
  }
}

/// Constrains a customer-facing screen on tablet/desktop while leaving mobile
/// untouched. The outer area can still show the application's background.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool admin;
  final Alignment alignment;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
    this.admin = false,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final maxWidth = admin
        ? responsive.adminContentWidth
        : responsive.customerContentWidth;

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          minWidth: 0,
        ),
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }
}

/// Useful for screens where the Scaffold itself should stay centered and
/// constrained on larger displays.
class ResponsiveScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Color? backgroundColor;
  final bool admin;
  final bool constrainBody;

  const ResponsiveScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundColor,
    this.admin = false,
    this.constrainBody = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = constrainBody
        ? ResponsiveContainer(
            admin: admin,
            child: body,
          )
        : body;

    return Scaffold(
      appBar: appBar,
      body: content,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      backgroundColor: backgroundColor,
    );
  }
}
