import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../services/local_storage_service.dart';
import '../utils/app_assets.dart';
import 'home_shell_view.dart';

/// A short introduction that ends in a useful action, and can be replayed
/// from Settings without replacing the user's current navigation stack.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  bool _finishing = false;

  static const _pages = [
    _OnboardingPageData(
      kicker: 'Get Started Fast',
      title: 'Manage Your Bikes',
      description:
          'Add your bikes with custom units and switch between them instantly from the top bar.',
      icon: Icons.two_wheeler_rounded,
    ),
    _OnboardingPageData(
      kicker: 'Daily Logging',
      title: 'Log Fuel In Seconds',
      description:
          'Use quick add for odometer, quantity, and cost. Mileage metrics are auto-calculated on every refill.',
      icon: Icons.local_gas_station_rounded,
    ),
    _OnboardingPageData(
      kicker: 'Insightful Dashboard',
      title: 'Dashboard Insights',
      description:
          'Track fuel economy, spending, refill behavior, and trends with summary cards and charts.',
      icon: Icons.insights_rounded,
    ),
    _OnboardingPageData(
      kicker: 'Explore Confidently',
      title: 'Ready for your next ride?',
      description: 'Add your first motorcycle, then record your first refuel.',
      icon: Icons.route_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish({bool addBike = false}) async {
    if (_finishing) return;
    // A replay is a normal pushed route: return to exactly where it began.
    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _finishing = true);
    try {
      await Get.find<LocalStorageService>().setBool(
        StorageKeys.onboardingSeen,
        true,
      );
      if (!mounted) return;
      Get.offAll(() => HomeShellView(openBikeForm: addBike));
    } catch (_) {
      if (mounted) setState(() => _finishing = false);
      rethrow;
    }
  }

  void _goTo(int index) {
    if (index < 0 || index >= _pages.length || !_pageController.hasClients) {
      return;
    }
    final duration = AppMotion.durationFor(context, AppMotion.standard);
    if (duration == Duration.zero) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: duration,
        curve: AppMotion.standardCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final replay = widget.isReplay;
    final last = _pageIndex == _pages.length - 1;
    final hasBikes = Get.find<BikeController>().bikes.isNotEmpty;
    final startWithBike = last && !replay && !hasBikes;
    final actionLabel = !last
        ? 'Next'
        : replay
        ? 'Done'
        : startWithBike
        ? 'Add Bike'
        : 'Get Started';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.md,
                AppSpacing.screenPadding,
                0,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: palette.accentSurface,
                    backgroundImage: const AssetImage(AppAssets.playstoreIcon),
                  ),
                  const SizedBox(width: AppSpacing.iconGap),
                  Expanded(
                    child: TrText(
                      'Moto Mileage',
                      style: text.titleMedium?.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (replay || !last)
                    TextButton(
                      onPressed: _finishing ? null : _finish,
                      child: Text(
                        replay
                            ? MaterialLocalizations.of(context).closeButtonLabel
                            : 'Skip'.tx,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) {
                  final item = _pages[index];
                  final (surface, foreground) = switch (index) {
                    0 => (palette.heroBackground, palette.heroForeground),
                    1 => (palette.fuelSurface, palette.fuelForeground),
                    2 => (
                      palette.analyticsSurface,
                      palette.analyticsForeground,
                    ),
                    _ => (palette.accentSurface, palette.accentForeground),
                  };
                  return ExcludeSemantics(
                    excluding: index != _pageIndex,
                    child: SingleChildScrollView(
                      key: PageStorageKey('onboarding-step-$index'),
                      padding: AppInsets.page,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.cardGap,
                        children: [
                          AppSurface(
                            color: surface,
                            radius: AppRadii.hero,
                            backgroundIcon: item.icon,
                            iconColor: foreground,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  item.icon,
                                  size: AppIconSize.hero,
                                  color: foreground,
                                ),
                                const SizedBox(height: AppSpacing.contentGap),
                                TrText(
                                  item.kicker,
                                  style: text.labelMedium?.copyWith(
                                    color: foreground,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.labelGap),
                                Semantics(
                                  header: true,
                                  child: TrText(
                                    item.title,
                                    style: text.headlineLarge?.copyWith(
                                      color: foreground,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.contentGap),
                                TrText(
                                  index == _pages.length - 1 && hasBikes
                                      ? _pages[0].description
                                      : item.description,
                                  style: text.bodyLarge?.copyWith(
                                    color: foreground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _OnboardingPreview(index: index, hasBikes: hasBikes),
                          if (index == 0 || index == _pages.length - 1)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.offline_bolt_rounded,
                                  size: AppIconSize.sm,
                                  color: palette.primaryAccent,
                                ),
                                const SizedBox(width: AppSpacing.iconGap),
                                Expanded(
                                  child: TrText(
                                    'Works offline. No account required.',
                                    style: text.bodySmall?.copyWith(
                                      color: palette.secondaryText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.background,
                border: Border(top: BorderSide(color: palette.outline)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      liveRegion: true,
                      label: '${_pageIndex + 1} / ${_pages.length}',
                      child: ExcludeSemantics(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var index = 0; index < _pages.length; index++)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                ),
                                child: AnimatedContainer(
                                  duration: AppMotion.durationFor(
                                    context,
                                    AppMotion.press,
                                  ),
                                  width: index == _pageIndex ? 24 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: index == _pageIndex
                                        ? palette.primaryAccent
                                        : palette.outline,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(width: AppSpacing.iconGap),
                            Text(
                              '${_pageIndex + 1} / ${_pages.length}',
                              style: text.labelMedium?.copyWith(
                                color: palette.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.contentGap),
                    Row(
                      children: [
                        if (_pageIndex > 0) ...[
                          TextButton(
                            onPressed: _finishing
                                ? null
                                : () => _goTo(_pageIndex - 1),
                            child: Text(
                              MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.iconGap),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _finishing
                                ? null
                                : () {
                                    if (last) {
                                      _finish(addBike: startWithBike);
                                    } else {
                                      _goTo(_pageIndex + 1);
                                    }
                                  },
                            icon: Icon(
                              last
                                  ? startWithBike
                                        ? Icons.add_rounded
                                        : Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: AppIconSize.sm,
                            ),
                            label: TrText(actionLabel),
                          ),
                        ),
                      ],
                    ),
                    if (startWithBike)
                      TextButton(
                        onPressed: _finishing ? null : _finish,
                        child: const TrText('Explore first'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Read-only previews use the same surfaces, icon badges and control insets as
/// the app. They explain the workflow without creating fake user records.
class _OnboardingPreview extends StatelessWidget {
  const _OnboardingPreview({required this.index, required this.hasBikes});
  final bool hasBikes;
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = appPaletteOf(context);
    final rows = switch (index) {
      0 => [
        (
          Icons.two_wheeler_rounded,
          'Multi-bike support',
          'Instant active bike switching',
          p.heroBackground,
          p.heroForeground,
        ),
        (
          Icons.straighten_rounded,
          'Unit Preferences',
          'Per-bike distance & fuel unit',
          p.accentSurface,
          p.accentForeground,
        ),
      ],
      1 => [
        (
          Icons.speed_rounded,
          'Odometer',
          'Quick Add form',
          p.fuelSurface,
          p.fuelForeground,
        ),
        (
          Icons.local_gas_station_rounded,
          'Fuel Quantity',
          'Station suggestions from history',
          p.fuelSurface,
          p.fuelForeground,
        ),
        (
          Icons.payments_rounded,
          'Total Cost',
          'Auto trip, mileage, and cost-per-distance',
          p.fuelSurface,
          p.fuelForeground,
        ),
      ],
      2 => [
        (
          Icons.insights_rounded,
          'Mileage and expense trends',
          'Fuel type cost split',
          p.analyticsSurface,
          p.analyticsForeground,
        ),
        (
          Icons.build_rounded,
          'Maintenance reminders',
          'Next Due',
          p.maintenanceSurface,
          p.maintenanceForeground,
        ),
        (
          Icons.backup_rounded,
          'CSV export and JSON backup',
          'Offline restore anytime',
          p.expenseSurface,
          p.expenseForeground,
        ),
      ],
      _ => [
        (
          Icons.two_wheeler_rounded,
          hasBikes ? 'Manage Your Bikes' : 'Add Your First Bike',
          'Per-bike distance & fuel unit',
          p.accentSurface,
          p.accentForeground,
        ),
        (
          Icons.local_gas_station_rounded,
          'Log Fuel In Seconds',
          'Quick Add form',
          p.fuelSurface,
          p.fuelForeground,
        ),
      ],
    };
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.contentGap,
        children: [
          for (final (icon, title, description, surface, foreground) in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIconBadge(
                  icon: icon,
                  surface: surface,
                  foreground: foreground,
                ),
                const SizedBox(width: AppSpacing.iconGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: p.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.labelGap),
                      TrText(
                        description,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: p.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.kicker,
    required this.title,
    required this.description,
    required this.icon,
  });
  final String kicker;
  final String title;
  final String description;
  final IconData icon;
}
