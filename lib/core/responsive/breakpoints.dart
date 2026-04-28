import 'package:flutter/widgets.dart';

/// Responsive breakpoints.
///
/// - mobile   : width  < 600
/// - tablet   : 600  ≤ width < 1024
/// - desktop  : 1024 ≤ width
class Breakpoints {
  Breakpoints._();

  static const double mobile = 600;
  static const double tablet = 1024;
  static const double desktop = 1440;

  static bool isMobile(BuildContext c) => MediaQuery.sizeOf(c).width < mobile;
  static bool isTablet(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    return w >= mobile && w < tablet;
  }

  static bool isDesktop(BuildContext c) =>
      MediaQuery.sizeOf(c).width >= tablet;

  /// Returns `true` for ≥ 1440 (large-desktop specific layouts if needed).
  static bool isLargeDesktop(BuildContext c) =>
      MediaQuery.sizeOf(c).width >= desktop;
}
