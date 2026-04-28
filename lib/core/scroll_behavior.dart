import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Enables mouse- and trackpad-drag scrolling on Flutter Web/desktop so
/// horizontally-scrollable tables and long lists feel natural with a
/// trackpad. Default Flutter behaviour disables `mouse` in `dragDevices`.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
