import 'package:flutter/material.dart';

/// Helper class untuk memudahkan implementasi responsive design
/// di seluruh halaman aplikasi M-walletku.
///
/// Breakpoints:
/// - Small Phone  : < 360dp
/// - Normal Phone : 360 - 600dp
/// - Large Phone  : 600 - 840dp
/// - Tablet       : > 840dp
class ResponsiveHelper {
  // Breakpoints
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static bool isSmallPhone(BuildContext context) =>
      screenWidth(context) < 360;

  static bool isNormalPhone(BuildContext context) {
    final w = screenWidth(context);
    return w >= 360 && w < 600;
  }

  static bool isLargePhone(BuildContext context) {
    final w = screenWidth(context);
    return w >= 600 && w < 840;
  }

  static bool isTablet(BuildContext context) =>
      screenWidth(context) >= 840;

  static bool isWideScreen(BuildContext context) =>
      screenWidth(context) >= 600;

  // Layout
  static double contentMaxWidth(BuildContext context) {
    final w = screenWidth(context);
    if (w >= 840) return 620;
    if (w >= 600) return 520;
    return w;
  }

  static double horizontalPadding(BuildContext context) {
    final w = screenWidth(context);
    if (w >= 840) return 32;
    if (w >= 600) return 28;
    if (w >= 360) return 20;
    return 16;
  }

  static double verticalSpacing(BuildContext context) {
    if (isTablet(context)) return 28;
    if (isLargePhone(context)) return 24;
    return 20;
  }

  // Typography
  static double scaledFont(BuildContext context, double baseSize) {
    final w = screenWidth(context);
    if (w >= 840) return baseSize * 1.2;
    if (w >= 600) return baseSize * 1.1;
    if (w < 360) return baseSize * 0.9;
    return baseSize;
  }

  // Component Sizes
  static double buttonHeight(BuildContext context) {
    if (isTablet(context)) return 60;
    if (isLargePhone(context)) return 56;
    return 52;
  }

  static double cardRadius(BuildContext context) {
    if (isTablet(context)) return 24;
    if (isLargePhone(context)) return 20;
    return 16;
  }

  static double avatarSize(BuildContext context) {
    if (isTablet(context)) return 80;
    if (isLargePhone(context)) return 64;
    return 48;
  }

  static double cardPadding(BuildContext context) {
    if (isTablet(context)) return 24;
    if (isLargePhone(context)) return 20;
    return 16;
  }

  static double appBarHeight(BuildContext context) {
    if (isTablet(context)) return 110;
    if (isLargePhone(context)) return 100;
    return 90;
  }

  // Wrapper Widget
  static Widget centered({
    required BuildContext context,
    required Widget child,
    bool withPadding = true,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: contentMaxWidth(context)),
        child: withPadding
            ? Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding(context),
                ),
                child: child,
              )
            : child,
      ),
    );
  }
}
