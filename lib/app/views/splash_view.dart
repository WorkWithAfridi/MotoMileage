import 'package:flutter/material.dart';

import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../utils/app_assets.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  bool _animateIn = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 60), () {
      if (!mounted) return;
      setState(() => _animateIn = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final disabledAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: Center(
        child: AnimatedSlide(
          offset: _animateIn ? Offset.zero : const Offset(0, 0.06),
          duration: disabledAnimations ? Duration.zero : AppMotion.large,
          curve: AppMotion.standardCurve,
          child: AnimatedOpacity(
            opacity: _animateIn ? 1 : 0,
            duration: disabledAnimations ? Duration.zero : AppMotion.standard,
            curve: AppMotion.standardCurve,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.92, end: 1),
                  duration: disabledAnimations
                      ? Duration.zero
                      : AppMotion.large,
                  curve: AppMotion.enterCurve,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: palette.heroBackground,
                      borderRadius: BorderRadius.circular(AppRadii.hero),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      child: Image.asset(
                        AppAssets.playstoreIcon,
                        width: 76,
                        height: 76,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                TrText(
                  'Moto Mileage',
                  style: text.headlineLarge?.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TrText(
                  'Track fuel. Ride smarter.',
                  style: text.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: palette.primaryAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
