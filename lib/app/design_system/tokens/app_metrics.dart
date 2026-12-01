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

  /// Roles: use these instead of choosing a raw size per component.
  static const double screenPadding = xl;
  static const double cardPadding = xl;
  static const double cardGap = lg;
  static const double gridGap = md;
  static const double sectionGap = xxxl;
  static const double contentGap = lg;
  static const double fieldGap = lg;
  static const double iconGap = md;
  static const double labelGap = xs;

  /// Clearance for the floating navigation and page actions.
  static const double tabBottomPadding = 128;

  static const double controlHeight = 48;

  /// Minimum interactive target size (material accessibility guidance).
  static const double minTouchTarget = 44;
}

/// Shared insets by purpose. Compact controls deliberately differ from cards.
abstract final class AppInsets {
  static const page = EdgeInsets.all(AppSpacing.screenPadding);
  static const tabPage = EdgeInsets.fromLTRB(
    AppSpacing.screenPadding,
    AppSpacing.screenPadding,
    AppSpacing.screenPadding,
    AppSpacing.tabBottomPadding,
  );
  static const card = EdgeInsets.all(AppSpacing.cardPadding);
  static const notice = EdgeInsets.all(AppSpacing.lg);
  static const compact = EdgeInsets.all(AppSpacing.md);
  static const control = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );
  static const accessory = EdgeInsets.all(AppSpacing.sm);
  static const menu = EdgeInsets.all(AppSpacing.sm);
  static const menuItem = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.md,
  );
  // The close button supplies its own trailing 8 px, aligning both edges.
  static const menuHeader = EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.md,
    AppSpacing.sm,
    AppSpacing.sm,
  );
  static const dialogTitle = EdgeInsets.fromLTRB(
    AppSpacing.cardPadding,
    AppSpacing.cardPadding,
    AppSpacing.cardPadding,
    AppSpacing.contentGap,
  );
  static const dialogBody = EdgeInsets.fromLTRB(
    AppSpacing.cardPadding,
    0,
    AppSpacing.cardPadding,
    AppSpacing.cardPadding,
  );
  static const dialogActions = dialogBody;
  static const dialogIcon = EdgeInsets.fromLTRB(
    AppSpacing.cardPadding,
    AppSpacing.cardPadding,
    AppSpacing.cardPadding,
    0,
  );
  static const dialogTitleWithIcon = EdgeInsets.fromLTRB(
    AppSpacing.cardPadding,
    AppSpacing.contentGap,
    AppSpacing.cardPadding,
    AppSpacing.contentGap,
  );
  static const emptyState = EdgeInsets.all(AppSpacing.xxxl);
  static const navigation = EdgeInsets.fromLTRB(
    AppSpacing.screenPadding,
    0,
    AppSpacing.screenPadding,
    AppSpacing.lg,
  );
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

  static Duration durationFor(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}

/// Icon sizes used across the redesign.
abstract final class AppIconSize {
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 28;
  static const double hero = 36;
}
