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

/// Floating pill navigation with a rounded inactive tab and an expanded active
/// tab that shows an accented icon circle plus its label.
///
/// The component never manages selection state itself and performs no routing;
/// it reports taps through [onDestinationSelected].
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

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final animationsDisabled = MediaQuery.disableAnimationsOf(context);
    final duration = animationsDisabled ? Duration.zero : AppMotion.navigation;
    final text = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = destinations.length;
        if (count == 0) return const SizedBox.shrink();

        final gap = AppSpacing.xs;
        final pillWidth = constraints.maxWidth.clamp(0.0, 560.0);
        final innerWidth = pillWidth - (AppSpacing.sm * 2);
        final gaps = gap * (count - 1);
        final inactiveWidth = constraints.maxWidth < 360 ? 40.0 : 46.0;
        final activeWidth = (innerWidth - gaps - (inactiveWidth * (count - 1)))
            .clamp(80.0, 158.0);

        return Center(
          child: Container(
            width: pillWidth,
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: palette.navigationBackground,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < count; i++)
                  _NavTab(
                    destination: destinations[i],
                    selected: i == selectedIndex,
                    width: i == selectedIndex ? activeWidth : inactiveWidth,
                    duration: duration,
                    palette: palette,
                    labelStyle: text.labelSmall?.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                    onTap: () => onDestinationSelected(i),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.destination,
    required this.selected,
    required this.width,
    required this.duration,
    required this.palette,
    required this.labelStyle,
    required this.onTap,
  });

  final AppNavDestination destination;
  final bool selected;
  final double width;
  final Duration duration;
  final AppPalette palette;
  final TextStyle? labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = selected
        ? (destination.activeIcon ?? destination.icon)
        : destination.icon;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.semanticLabel ?? destination.label,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.standardCurve,
        width: width,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? palette.elevatedSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: selected
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      final leftInset = (constraints.maxWidth - 44).clamp(
                        0.0,
                        AppSpacing.sm,
                      );
                      final showLabel = constraints.maxWidth - leftInset >= 44;
                      return Padding(
                        padding: EdgeInsets.only(left: leftInset),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 40,
                              height: 52,
                              child: Center(
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: palette.accentSurface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    icon,
                                    size: AppIconSize.md,
                                    color: palette.accentForeground,
                                  ),
                                ),
                              ),
                            ),
                            if (showLabel) ...[
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.zero,
                                  child: AnimatedSwitcher(
                                    duration: duration,
                                    child: Text(
                                      destination.label,
                                      key: ValueKey(destination.label),
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                      style: labelStyle,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  )
                : Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.navigationInactive,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: AppIconSize.md,
                        color:
                            palette.navigationInactive.computeLuminance() >
                                0.179
                            ? Colors.black
                            : Colors.white,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
