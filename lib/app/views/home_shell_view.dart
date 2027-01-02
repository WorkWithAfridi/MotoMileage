import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_data_controller.dart';
import '../controllers/bike_controller.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/components/app_floating_navigation.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import 'bike_form_view.dart';
import 'fuel_entry_form_view.dart';
import 'insights_view.dart';
import 'log_view.dart';
import 'service_view.dart';
import 'settings_view.dart';
import 'today_view.dart';
import 'widgets/app_routes.dart';

class HomeShellView extends StatefulWidget {
  const HomeShellView({super.key, this.openBikeForm = false});

  final bool openBikeForm;

  @override
  State<HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<HomeShellView> {
  int _index = 0;

  static const _tabs = [
    (
      label: 'Today',
      icon: Icons.speed_outlined,
      active: Icons.speed_rounded,
      view: TodayView(),
    ),
    (
      label: 'Log',
      icon: Icons.list_alt_outlined,
      active: Icons.list_alt_rounded,
      view: LogView(),
    ),
    (
      label: 'Service',
      icon: Icons.build_outlined,
      active: Icons.build_rounded,
      view: ServiceView(),
    ),
    (
      label: 'Insights',
      icon: Icons.insights_outlined,
      active: Icons.insights_rounded,
      view: InsightsView(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.openBikeForm) openPage<void>(context, const BikeFormView());
      final data = Get.find<AppDataController>();
      data.scheduleSync();
      data.widgets.listen(_logFuel);
    });
  }

  /// From a home screen widget or the launcher shortcut.
  void _logFuel() {
    if (!mounted || Get.find<BikeController>().activeBike == null) return;
    // Never on top of a half-filled form.
    if (AppFormPage.isOpen) return;
    openPage<void>(context, const FuelEntryFormView());
  }

  @override
  Widget build(BuildContext context) {
    final bikes = Get.find<BikeController>();
    return Obx(() {
      if (bikes.bikes.isEmpty) return const _EmptyGarage();
      final palette = appPaletteOf(context);
      final wide = MediaQuery.sizeOf(context).width >= 600;
      final destinations = [
        for (final tab in _tabs)
          AppNavDestination(
            icon: tab.icon,
            activeIcon: tab.active,
            label: tab.label.tx,
          ),
      ];
      void select(int value) => setState(() => _index = value);

      final content = AnimatedSwitcher(
        duration: AppMotion.durationFor(context, AppMotion.standard),
        switchInCurve: AppMotion.enterCurve,
        switchOutCurve: AppMotion.exitCurve,
        child: SafeArea(
          key: ValueKey(_index),
          bottom: false,
          child: _tabs[_index].view,
        ),
      );

      return Scaffold(
        body: !wide
            ? content
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SafeArea(
                    right: false,
                    child: AppNavigationRail(
                      destinations: destinations,
                      selectedIndex: _index,
                      onDestinationSelected: select,
                    ),
                  ),
                  Expanded(child: content),
                ],
              ),
        bottomNavigationBar: wide
            ? null
            : ColoredBox(
                color: palette.navigationBackground,
                child: SafeArea(
                  top: false,
                  child: AppFloatingNavigation(
                    destinations: destinations,
                    selectedIndex: _index,
                    onDestinationSelected: select,
                  ),
                ),
              ),
      );
    });
  }
}

class _EmptyGarage extends StatelessWidget {
  const _EmptyGarage();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: PaperScroll(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: 'Settings'.tx,
                onPressed: () => openPage<void>(context, const SettingsView()),
                icon: const Icon(Icons.settings_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.xxxxl),
            const DotMeter(progress: 0, overdue: true, dot: 16),
            const SizedBox(height: AppSpacing.xxl),
            TrText('Every ride starts at zero.', style: text.displaySmall),
            const SizedBox(height: AppSpacing.md),
            TrText(
              'Add your bike to start the record, or look around with sample data first.',
              style: text.bodyLarge?.copyWith(
                color: appPaletteOf(context).secondaryText,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton(
              onPressed: () => openPage<void>(context, const BikeFormView()),
              child: const TrText('Add Your First Bike'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () async {
                // Outlives this widget, and still sits below the ScaffoldMessenger.
                final page = Navigator.of(context).context;
                await Get.find<AppDataController>().loadDemoData();
                if (!page.mounted) return;
                showAppMessage(
                  page,
                  '',
                  'Sample data loaded. Remove it any time in Settings.',
                );
              },
              child: const TrText('Look around with sample data'),
            ),
          ],
        ),
      ),
    );
  }
}
