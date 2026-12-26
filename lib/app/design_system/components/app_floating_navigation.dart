import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';

/// A destination for [AppFloatingNavigation]. Labels are supplied already
/// localized by the caller via `.tx`.
@immutable
class AppNavDestination {
  const AppNavDestination({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.semanticLabel,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final String? semanticLabel;
}

/// Studio bottom navigation: a flat bar docked to the surface with a hairline
/// top border. Every destination always shows its label; the active one gets
/// an ink indicator behind its icon and a bolder label, so selection never
/// depends on colour alone.
///
/// The class name is kept from the earlier floating pill so call sites and
/// tests stay stable. It never manages selection state or routing itself.
class AppFloatingNavigation extends StatelessWidget {
  const AppFloatingNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const double height = 72;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    if (destinations.isEmpty) return const SizedBox.shrink();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.navigationBackground,
        border: Border(top: BorderSide(color: palette.outline)),
      ),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (var i = 0; i < destinations.length; i++)
              Expanded(
                child: _NavTab(
                  destination: destinations[i],
                  selected: i == selectedIndex,
                  palette: palette,
                  onTap: () => onDestinationSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.destination,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final AppNavDestination destination;
  final bool selected;
  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.durationFor(context, AppMotion.standard);
    final text = Theme.of(context).textTheme;
    final icon = selected
        ? (destination.activeIcon ?? destination.icon)
        : destination.icon;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.semanticLabel ?? destination.label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.standardCurve,
        decoration: BoxDecoration(color: palette.navigationBackground),
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: AppMotion.standardCurve,
                width: 56,
                height: 32,
                decoration: BoxDecoration(
                  color: selected
                      ? palette.navigationActive
                      : palette.navigationBackground,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Icon(
                  icon,
                  size: AppIconSize.lg,
                  color: selected
                      ? palette.onPrimaryAccent
                      : palette.navigationInactive,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Padding(
                padding: EdgeInsets.zero,
                child: Text(
                  destination.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.3),
                  style: text.labelMedium?.copyWith(
                    color: selected
                        ? palette.primaryText
                        : palette.navigationInactive,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wide-layout (≥ 600 dp) counterpart: a Material navigation rail themed by
/// `AppTheme`, separated from content by a hairline.
class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.navigationBackground,
        border: Border(right: BorderSide(color: palette.outline)),
      ),
      child: NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        leading: leading,
        groupAlignment: -0.85,
        destinations: [
          for (final destination in destinations)
            NavigationRailDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.activeIcon ?? destination.icon),
              label: Text(destination.label),
            ),
        ],
      ),
    );
  }
}
