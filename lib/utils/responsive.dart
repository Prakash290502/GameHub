import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';

enum ScreenType { mobile, tablet, desktop }

class Responsive {
  static ScreenType of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= AppSizes.mobileMax) return ScreenType.mobile;
    if (width <= AppSizes.tabletMax) return ScreenType.tablet;
    return ScreenType.desktop;
  }

  static bool isMobile(BuildContext context) =>
      of(context) == ScreenType.mobile;

  static bool isTabletOrLarger(BuildContext context) =>
      of(context) != ScreenType.mobile;

  /// Max content width on large screens.
  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final type = of(context);
    switch (type) {
      case ScreenType.mobile:
        return width;
      case ScreenType.tablet:
        return width * 0.92;
      case ScreenType.desktop:
        return 1100;
    }
  }

  static double horizontalPadding(BuildContext context) {
    return switch (of(context)) {
      ScreenType.mobile => AppSizes.paddingMd,
      ScreenType.tablet => AppSizes.paddingLg,
      ScreenType.desktop => AppSizes.paddingXl,
    };
  }

  static int gridColumns(BuildContext context) {
    return switch (of(context)) {
      ScreenType.mobile => 2,
      ScreenType.tablet => 3,
      ScreenType.desktop => 4,
    };
  }
}

/// Centers content on web/tablet with side padding.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Responsive.contentWidth(context)),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: hPad),
          child: child,
        ),
      ),
    );
  }
}
