import 'package:flutter/material.dart';

class Responsive {
  Responsive._();

  static int gridColumns(double width) {
    if (width >= 1200) return 5;
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  static double gridMainExtent(double width) {
    if (width < 360) return 280;
    if (width < 600) return 295;
    return 310;
  }

  static EdgeInsets pagePadding(double width) {
    final h = width < 360 ? 12.0 : 16.0;
    return EdgeInsets.all(h);
  }

  static bool isCompact(double width) => width < 400;

  static bool isWide(double width) => width >= 760;

  static Widget constrainContent({
    required BuildContext context,
    required Widget child,
    double maxWidth = 960,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
