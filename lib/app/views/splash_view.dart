import 'package:flutter/material.dart';

import '../design_system/theme/app_palette.dart';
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
          child: CircleAvatar(
            radius: 56,
            backgroundColor: palette.accentSurface,
            backgroundImage: const AssetImage(AppAssets.playstoreIcon),
          ),
        ),
      ),
    );
  }
}
