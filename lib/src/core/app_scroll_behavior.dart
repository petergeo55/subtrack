import 'package:flutter/material.dart';

/// App-wide scroll feel.
///
/// Android 12+ ships an aggressive **stretch** overscroll that visibly
/// distorts headings and the dashboard's gradient card when the list is
/// pulled hard, and the classic Android glow looks dated. We use an iOS-style
/// **bounce** on every platform instead: content springs back smoothly with
/// no distortion, feels premium, and matches how the app will feel on the
/// coming iOS build.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    // AlwaysScrollable so even short lists give the springy bounce.
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Bounce physics IS the overscroll feedback — no glow or stretch overlay.
    return child;
  }
}
