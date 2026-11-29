import 'package:flutter/material.dart';

import '../data/app_tips_database.dart';
import '../design_system/components/app_home_widgets.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';

class TipsView extends StatefulWidget {
  const TipsView({super.key});

  @override
  State<TipsView> createState() => _TipsViewState();
}

class _TipsViewState extends State<TipsView> {
  bool _showFuel = true;

  @override
  Widget build(BuildContext context) {
    final tips = _showFuel
        ? AppTipsDatabase.fuelTips
        : AppTipsDatabase.maintenanceTips;
    final label = _showFuel ? 'Fuel Tips' : 'Maintenance Tips';
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final surface = _showFuel
        ? palette.fuelSurface
        : palette.maintenanceSurface;
    final foreground = _showFuel
        ? palette.fuelForeground
        : palette.maintenanceForeground;
    final icon = _showFuel
        ? Icons.local_gas_station_rounded
        : Icons.build_rounded;

    return Scaffold(
      appBar: AppBar(title: const TrText('Tips Library')),
      body: ListView(
        key: PageStorageKey('tips-$_showFuel'),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          AppSurface(
            color: palette.accentSurface,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIconBadge(icon: Icons.menu_book_rounded),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TrText(
                    'Local knowledge base with practical riding and upkeep guidance.',
                    style: text.bodyMedium?.copyWith(
                      color: palette.accentForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: true,
                icon: Icon(Icons.local_gas_station_outlined),
                label: TrText('Fuel DB'),
              ),
              ButtonSegment<bool>(
                value: false,
                icon: Icon(Icons.build_outlined),
                label: TrText('Maintenance DB'),
              ),
            ],
            selected: {_showFuel},
            onSelectionChanged: (selected) =>
                setState(() => _showFuel = selected.first),
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppSectionHeader(title: '$label (${tips.length})'),
          const SizedBox(height: AppSpacing.md),
          for (var index = 0; index < tips.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppSurface(
                backgroundIcon: icon,
                iconColor: foreground,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIconBadge(
                      icon: icon,
                      surface: surface,
                      foreground: foreground,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TrText(
                            '${index + 1}. ${tips[index].title}',
                            style: text.titleMedium?.copyWith(
                              color: palette.primaryText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TrText(
                            tips[index].description,
                            style: text.bodyMedium?.copyWith(
                              color: palette.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
