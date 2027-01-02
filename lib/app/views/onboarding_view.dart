import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../design_system/tokens/app_typography.dart';
import '../localization/localized_text.dart';
import '../services/local_storage_service.dart';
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
    (
      figure: '042',
      title: 'Your bike, in numbers',
      description:
          'One odometer, one log, and what the bike needs next. Nothing else on the screen.',
    ),
    (
      figure: '4.2',
      title: 'Log fuel at the pump',
      description:
          'Type the odometer and two of quantity, price and total. The rest is worked out.',
    ),
    (
      figure: '90%',
      title: 'Never guess a service again',
      description:
          'Ten dots fill up as a service gets closer. An orange ring means it is overdue.',
    ),
    (
      figure: '0',
      title: 'Ready for your next ride?',
      description: 'Add your first motorcycle, then record your first refuel.',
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
                  const SignalDot(),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TrText(
                      'Moto Mileage',
                      style: text.titleMedium?.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w700,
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
                  return ExcludeSemantics(
                    excluding: index != _pageIndex,
                    child: SingleChildScrollView(
                      key: PageStorageKey('onboarding-step-$index'),
                      padding: AppInsets.page,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppSpacing.xxxl),
                          ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                item.figure,
                                style: AppTypography.heroMetric(
                                  text.displayLarge,
                                )?.copyWith(fontSize: 112, letterSpacing: -6),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          DotMeter(
                            progress: const [0.3, 0.6, 1.0, 0.0][index],
                            overdue: index >= 2,
                            dot: 14,
                          ),
                          const SizedBox(height: AppSpacing.xxxl),
                          Semantics(
                            header: true,
                            child: TrText(item.title, style: text.displaySmall),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TrText(
                            last && hasBikes
                                ? 'Your bikes are already here.'
                                : item.description,
                            style: text.bodyLarge?.copyWith(
                              color: palette.secondaryText,
                            ),
                          ),
                          if (index == 0 || index == _pages.length - 1) ...[
                            const SizedBox(height: AppSpacing.lg),
                            TrText(
                              'Works offline. No account required.',
                              style: text.bodyMedium?.copyWith(
                                color: palette.secondaryText,
                              ),
                            ),
                          ],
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
