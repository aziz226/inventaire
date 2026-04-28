import 'package:flutter/widgets.dart';

import 'breakpoints.dart';

typedef ResponsiveWidgetBuilder = Widget Function(BuildContext context);

/// Builds different widget trees per breakpoint.
///
/// `tablet` and `mobile` fall back to `desktop` when omitted, so you can
/// opt-in progressively.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.desktop,
    this.tablet,
    this.mobile,
  });

  final ResponsiveWidgetBuilder desktop;
  final ResponsiveWidgetBuilder? tablet;
  final ResponsiveWidgetBuilder? mobile;

  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isMobile(context)) {
      return (mobile ?? tablet ?? desktop)(context);
    }
    if (Breakpoints.isTablet(context)) {
      return (tablet ?? desktop)(context);
    }
    return desktop(context);
  }
}

/// Returns one of three values depending on the current breakpoint.
T responsiveValue<T>(
  BuildContext context, {
  required T desktop,
  T? tablet,
  T? mobile,
}) {
  if (Breakpoints.isMobile(context)) return mobile ?? tablet ?? desktop;
  if (Breakpoints.isTablet(context)) return tablet ?? desktop;
  return desktop;
}
