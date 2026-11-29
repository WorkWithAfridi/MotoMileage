import 'package:flutter/material.dart';

/// Spacing, radius and motion primitives shared by every redesigned screen.
///
/// These values are the single source of truth for the design system. Feature
/// widgets must consume these instead of hard-coded pixel values.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double xxxxl = 40;
  static const double xxxxxl = 48;

  /// Default horizontal inset for page content.
  static const double screenPadding = 20;

  /// Minimum interactive target size (material accessibility guidance).
  static const double minTouchTarget = 44;
}

abstract final class AppRadii {
  static const double xs = 10;
  static const double sm = 14;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 28;
  static const double hero = 32;
  static const double pill = 999;
}

abstract final class AppMotion {
  static const Duration press = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration navigation = Duration(milliseconds: 260);
  static const Duration large = Duration(milliseconds: 320);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve enterCurve = Curves.easeOutBack;
}

/// Icon sizes used across the redesign.
abstract final class AppIconSize {
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 28;
  static const double hero = 36;
}
