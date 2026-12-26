import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/bike_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_floating_navigation.dart';
import '../design_system/components/app_surface.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';
import '../services/demo_data_service.dart';
import 'dashboard_view.dart';
import 'fuel_logs_view.dart';
import 'home_view.dart';
import 'maintenance_view.dart';
import 'settings_view.dart';
import 'bike_form_view.dart';
import 'widgets/bike_selector_menu.dart';
import 'fuel_entry_form_view.dart';
import 'maintenance_form_view.dart';

class HomeShellView extends StatefulWidget {
  const HomeShellView({super.key, this.openBikeForm = false});

  final bool openBikeForm;

  @override
  State<HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<HomeShellView> {
  int _index = 0;
  final GlobalKey _bikeSelectorKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.openBikeForm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(
          context,
        ).push<void>(MaterialPageRoute(builder: (_) => const BikeFormView()));
      });
    }
  }

  static final List<Widget> _tabs = [
    HomeView(),
    FuelLogsView(),
    MaintenanceView(),
    DashboardView(),
    SettingsView(),
  ];

  static const _destinations = [
    'Home',
    'Fuel',
    'Maintenance',
    'Insights',
    'Settings',
  ];

  static const _icons = [
    Icons.home_outlined,
    Icons.local_gas_station_outlined,
    Icons.build_outlined,
    Icons.insights_outlined,
    Icons.settings_outlined,
  ];

  static const _activeIcons = [
    Icons.home_rounded,
    Icons.local_gas_station,
    Icons.build,
    Icons.insights_rounded,
    Icons.settings,
  ];

  Future<void> _showBikeSelectorMenu(
    BuildContext context, {
    required BikeController bikeController,
    required String? activeBikeId,
  }) async {
    final selected = await showBikeSelectorMenu(
      context: context,
      anchorKey: _bikeSelectorKey,
      bikeController: bikeController,
      activeBikeId: activeBikeId,
    );
    if (selected != null) {
      await bikeController.setActiveBike(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bikeController = Get.find<BikeController>();
    final settingsController = Get.find<SettingsController>();
    final fuelController = Get.find<FuelController>();
    final maintenanceController = Get.find<MaintenanceController>();
    final demoDataService = Get.find<DemoDataService>();

    return Obx(() {
      final activeBike = bikeController.activeBike;
      final hasBikes = bikeController.bikes.isNotEmpty;
      final palette = appPaletteOf(context);
      final transitionDuration = AppMotion.durationFor(
        context,
        AppMotion.standard,
      );
      final wide = MediaQuery.sizeOf(context).width >= 600;
      final navDestinations = [
        for (var i = 0; i < _destinations.length; i++)
          AppNavDestination(
            icon: _icons[i],
            activeIcon: _activeIcons[i],
            label: _destinations[i].tx,
            semanticLabel: _destinations[i].tx,
          ),
      ];
      void selectTab(int value) => setState(() => _index = value);

      return Scaffold(
        appBar: (!hasBikes || _index != 0)
            ? AppBar(
                title: hasBikes
                    ? InkWell(
                        key: _bikeSelectorKey,
                        borderRadius: BorderRadius.circular(AppRadii.control),
                        onTap: () => _showBikeSelectorMenu(
                          context,
                          bikeController: bikeController,
                          activeBikeId: activeBike?.id,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: TrText(
                                  activeBike == null
                                      ? 'Select Bike'
                                      : '${activeBike.name} (${activeBike.model})',
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(color: palette.primaryText),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Icon(
                                Icons.expand_more_rounded,
                                color: palette.primaryAccent,
                              ),
                            ],
                          ),
                        ),
                      )
                    : const TrText('Moto Mileage'),
                actions: [
                  IconButton(
                    tooltip: 'Add Bike'.tx,
                    onPressed: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(builder: (_) => const BikeFormView()),
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  if (activeBike != null)
                    PopupMenuButton<String>(
                      position: PopupMenuPosition.under,
                      offset: const Offset(0, AppSpacing.xs),
                      onSelected: (value) async {
                        if (value == 'edit') {
                          await Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => BikeFormView(bike: activeBike),
                            ),
                          );
                        }
                        if (value == 'delete') {
                          final confirmed = await confirmBikeDeletion(
                            context,
                            bikeName: activeBike.name,
                          );
                          if (confirmed) {
                            await bikeController.deleteBike(activeBike.id);
                          }
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: TrText('Edit Bike'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: TrText('Delete Bike'),
                        ),
                      ],
                    ),
                ],
              )
            : null,
        body: !hasBikes
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: AppSurface(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TrText(
                            'No bikes added yet.',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TrText(
                            'Start fresh with a new bike or load demo data to explore the app.',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.contentGap),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) => const BikeFormView(),
                                  ),
                                );
                              },
                              child: const TrText('Add Your First Bike'),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () async {
                                await demoDataService.populateDemoData();
                                settingsController.reload();
                                await bikeController.reload();
                                await fuelController.reloadActiveBike();
                                await maintenanceController.reloadActiveBike();
                                if (!context.mounted) return;
                                showAppMessage(
                                  context,
                                  'Demo Loaded'.tx,
                                  'Template dataset is ready. Explore the app.'
                                      .tx,
                                );
                              },
                              child: const TrText('Load Template'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : _withRail(
                wide: wide,
                rail: AppNavigationRail(
                  destinations: navDestinations,
                  selectedIndex: _index,
                  onDestinationSelected: selectTab,
                ),
                child: AnimatedSwitcher(
                  duration: transitionDuration,
                  switchInCurve: AppMotion.standardCurve,
                  switchOutCurve: AppMotion.exitCurve,
                  transitionBuilder: (child, animation) {
                    final offset = Tween<Offset>(
                      begin: const Offset(0.02, 0),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: offset, child: child),
                    );
                  },
                  child: SafeArea(
                    top: _index == 0,
                    bottom: false,
                    child: KeyedSubtree(
                      key: ValueKey(_index),
                      child: _tabs[_index],
                    ),
                  ),
                ),
              ),
        floatingActionButton: !hasBikes || _index == 0
            ? null
            : AnimatedSwitcher(
                duration: transitionDuration,
                switchInCurve: AppMotion.enterCurve,
                switchOutCurve: AppMotion.exitCurve,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.bottomRight,
                    children: <Widget>[...previousChildren, ?currentChild],
                  );
                },
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: _buildFabForIndex(context, index: _index),
              ),
        bottomNavigationBar: !hasBikes || wide
            ? null
            : ColoredBox(
                color: palette.navigationBackground,
                child: SafeArea(
                  top: false,
                  child: AppFloatingNavigation(
                    destinations: navDestinations,
                    selectedIndex: _index,
                    onDestinationSelected: selectTab,
                  ),
                ),
              ),
      );
    });
  }

  Widget _withRail({
    required bool wide,
    required Widget rail,
    required Widget child,
  }) {
    if (!wide) return child;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(right: false, child: rail),
        Expanded(child: child),
      ],
    );
  }

  Widget _buildFabForIndex(BuildContext context, {required int index}) {
    if (index == 1) {
      return FloatingActionButton.extended(
        key: const ValueKey('fuelFab'),
        heroTag: 'fuelFab',
        onPressed: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const FuelEntryFormView()),
          );
        },
        icon: const Icon(Icons.local_gas_station_outlined),
        label: const TrText('Quick Add'),
      );
    }

    if (index == 2) {
      return FloatingActionButton.extended(
        key: const ValueKey('maintenanceFab'),
        heroTag: 'maintenanceFab',
        onPressed: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const MaintenanceFormView()),
          );
        },
        icon: const Icon(Icons.build_circle_outlined),
        label: const TrText('Add Maintenance'),
      );
    }

    return const SizedBox.shrink(key: ValueKey('noFab'));
  }
}
