import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../services/local_storage_service.dart';
import 'home_shell_view.dart';
import 'widgets/onboarding_ideas.dart';

/// Why the app works the way it does, one idea per page, each with something
/// to see or try. It ends in a useful action, and can be replayed from
/// Settings without replacing the user's current navigation stack.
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

  static const List<({String title, String description, Widget idea})>
  _pages = [
    (
      title: 'Your bike talks in small numbers',
      description:
          'A dry chain or a soft tyre costs a little mileage long before you feel it. Written down, it is easy to see.',
      idea: TankStory(),
    ),
    (
      title: 'Ten seconds at the pump',
      description:
          'Fill to the top and note the odometer. Full tank to full tank is the honest way to measure mileage, so it is the only way this app does it.',
      idea: TryMileage(),
    ),
    (
      title: 'You ride. The app remembers.',
      description:
          'Parts wear with every kilometre, and some with time. Each job gets ten dots, so one look tells you how close it is.',
      idea: TryService(),
    ),
    (
      title: 'Calm by design',
      description: 'What we left out matters as much as what is in.',
      idea: IdeaList(
        items: [
          (
            title: 'No streaks',
            detail:
                'A parked bike is not a failure. There is nothing here to lose.',
          ),
          (
            title: 'No made-up numbers',
            detail:
                'Until there is enough to measure, you see a dash. An estimate always says it is one.',
          ),
          (
            title: 'No account',
            detail:
                'Your records stay on this phone. Make a backup whenever you like.',
          ),
        ],
      ),
    ),
    (
      title: 'Start with one number',
      description:
          'There is nothing to catch up on. The record starts with what your odometer says now.',
      idea: FirstSteps(),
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

  Widget _page(BuildContext context, int index, {required bool hasBikes}) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final item = _pages[index];
    return ExcludeSemantics(
      excluding: index != _pageIndex,
      child: SingleChildScrollView(
        key: PageStorageKey('onboarding-step-$index'),
        padding: AppInsets.page,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xl),
                Semantics(
                  header: true,
                  child: TrText(item.title, style: text.displaySmall),
                ),
                const SizedBox(height: AppSpacing.md),
                TrText(
                  index == _pages.length - 1 && hasBikes && !widget.isReplay
                      ? 'Your bikes are already here.'
                      : item.description,
                  style: text.bodyLarge?.copyWith(color: palette.secondaryText),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                item.idea,
              ],
            ),
          ),
        ),
      ),
    );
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

    return PopScope(
      // System back turns a page back before it leaves.
      canPop: _pageIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_finishing) _goTo(_pageIndex - 1);
      },
      child: Scaffold(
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
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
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
                                ? MaterialLocalizations.of(
                                    context,
                                  ).closeButtonLabel
                                : 'Skip'.tx,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  itemBuilder: (context, index) =>
                      _page(context, index, hasBikes: hasBikes),
                ),
              ),
              _footer(
                context,
                last: last,
                startWithBike: startWithBike,
                actionLabel: actionLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footer(
    BuildContext context, {
    required bool last,
    required bool startWithBike,
    required String actionLabel,
  }) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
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
                            borderRadius: BorderRadius.circular(AppRadii.pill),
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
                    onPressed: _finishing ? null : () => _goTo(_pageIndex - 1),
                    child: Text(
                      MaterialLocalizations.of(context).backButtonTooltip,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.iconGap),
                ],
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _finishing
                        ? null
                        : () => last
                              ? _finish(addBike: startWithBike)
                              : _goTo(_pageIndex + 1),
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
    );
  }
}
