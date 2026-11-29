import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../services/local_storage_service.dart';
import 'home_shell_view.dart';

/// Six-page walkthrough. Content and flow are unchanged; presentation now uses
/// the active semantic palette and shared motion/spacing tokens.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _pages = [
    _OnboardingPageData(
      kicker: 'Get Started Fast',
      title: 'Manage Your Bikes',
      description:
          'Add your bikes with custom units and switch between them instantly from the top bar.',
      icon: Icons.two_wheeler,
      highlights: [
        'Multi-bike support',
        'Per-bike distance & fuel unit',
        'Instant active bike switching',
      ],
    ),
    _OnboardingPageData(
      kicker: 'Daily Logging',
      title: 'Log Fuel In Seconds',
      description:
          'Use quick add for odometer, quantity, and cost. Mileage metrics are auto-calculated on every refill.',
      icon: Icons.local_gas_station,
      highlights: [
        'Quick Add form',
        'Station suggestions from history',
        'Auto trip, mileage, and cost-per-distance',
      ],
    ),
    _OnboardingPageData(
      kicker: 'Insightful Dashboard',
      title: 'Dashboard Insights',
      description:
          'Track fuel economy, spending, refill behavior, and trends with summary cards and charts.',
      icon: Icons.query_stats,
      highlights: [
        'Mileage and expense trends',
        'Fuel type cost split',
        'Tip of the Day and quick insights',
      ],
    ),
    _OnboardingPageData(
      kicker: 'Station Intelligence',
      title: 'Fuel Station Report',
      description:
          'Compare stations by total spend, fuel volume, refill count, and average mileage performance.',
      icon: Icons.local_gas_station_outlined,
      highlights: [
        'Top stations by spend',
        'Avg price per unit',
        'Most used and best mileage station',
      ],
    ),
    _OnboardingPageData(
      kicker: 'Bike Care',
      title: 'Maintenance & Backup',
      description:
          'Log service entries, get due reminders, export CSV, and create local JSON backups.',
      icon: Icons.build_circle,
      highlights: [
        'Maintenance reminders',
        'CSV export and JSON backup',
        'Offline restore anytime',
      ],
    ),
    _OnboardingPageData(
      kicker: 'Explore Confidently',
      title: 'Try Demo Data',
      description:
          'Load a rich demo dataset from Settings to explore features quickly. Reset data whenever needed.',
      icon: Icons.dataset_outlined,
      highlights: [
        'Bangladesh-based sample dataset',
        'Great for first-time walkthrough',
        'One-tap reset from Settings',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    final storage = Get.find<LocalStorageService>();
    await storage.setBool(StorageKeys.onboardingSeen, true);
    if (!mounted) return;
    Get.offAll(() => const HomeShellView());
  }

  List<Color> _accents(AppPalette palette) => [
    palette.heroForeground,
    palette.fuelForeground,
    palette.maintenanceForeground,
    palette.analyticsForeground,
    palette.expenseForeground,
    palette.accentForeground,
  ];

  List<Color> _surfaces(AppPalette palette) => [
    palette.heroBackground,
    palette.fuelSurface,
    palette.analyticsSurface,
    palette.fuelSurface,
    palette.maintenanceSurface,
    palette.accentSurface,
  ];

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final accents = _accents(palette);
    final surfaces = _surfaces(palette);
    final isLastPage = _pageIndex == _pages.length - 1;
    final disabledAnimations = MediaQuery.disableAnimationsOf(context);
    final pageDuration = disabledAnimations
        ? Duration.zero
        : AppMotion.standard;

    return Scaffold(
      backgroundColor: palette.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (isLastPage) {
            _finishOnboarding();
            return;
          }
          _pageController.nextPage(
            duration: pageDuration,
            curve: AppMotion.standardCurve,
          );
        },
        child: Icon(
          isLastPage ? Icons.check_rounded : Icons.arrow_forward_rounded,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xl,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: palette.accentSurface,
                    child: Icon(
                      Icons.two_wheeler_rounded,
                      size: AppIconSize.sm,
                      color: palette.primaryAccent,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TrText(
                      'Moto Mileage',
                      style: text.titleMedium?.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: const TrText('Skip'),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (value) => setState(() => _pageIndex = value),
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    final color = accents[index % accents.length];
                    final surface = surfaces[index % surfaces.length];
                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                              child: TrText(
                                item.kicker,
                                style: text.labelSmall?.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            Center(
                              child: Container(
                                width: 136,
                                height: 136,
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.hero,
                                  ),
                                ),
                                child: Icon(item.icon, size: 60, color: color),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            TrText(
                              item.title,
                              style: text.headlineLarge?.copyWith(
                                color: palette.primaryText,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TrText(
                              item.description,
                              style: text.bodyLarge?.copyWith(
                                color: palette.secondaryText,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            ...item.highlights.map(
                              (point) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: AppIconSize.sm,
                                      color: color,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: TrText(
                                        point,
                                        style: text.bodyMedium?.copyWith(
                                          color: palette.primaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  final isActive = index == _pageIndex;
                  return AnimatedContainer(
                    duration: disabledAnimations
                        ? Duration.zero
                        : AppMotion.press,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive ? palette.primaryAccent : palette.outline,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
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
    required this.highlights,
  });

  final String kicker;
  final String title;
  final String description;
  final IconData icon;
  final List<String> highlights;
}
