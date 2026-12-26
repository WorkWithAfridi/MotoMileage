import 'package:flutter/material.dart';

import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../utils/app_assets.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Semantics(
          image: true,
          label: 'Moto Mileage',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 56,
                backgroundColor: palette.surfaceSubtle,
                backgroundImage: const AssetImage(AppAssets.playstoreIcon),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ExcludeSemantics(
                child: Text(
                  'Moto Mileage',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: palette.primaryText,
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
