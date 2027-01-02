import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/bindings/initial_binding.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_floating_navigation.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/home_shell_view.dart';

void main() {
  tearDown(() => Get.reset());

  testWidgets('each tab restores its own scroll position after navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final storage = _MemoryStorage();
    await storage.setJsonList(StorageKeys.bikes, [
      {
        'id': 'bike',
        'name': 'Test Bike',
        'manufacturer': 'Honda',
        'model': 'CB',
        'distanceUnit': 'km',
        'fuelUnit': 'liters',
      },
    ]);
    await storage.setString(StorageKeys.activeBikeId, 'bike');
    await storage.setJsonList(StorageKeys.fuelLogs('bike'), [
      for (var i = 0; i < 30; i++)
        {
          'id': 'fuel-$i',
          'bikeId': 'bike',
          'odometer': 1000 + i * 200,
          'tripDistance': i == 0 ? null : 200,
          'mileage': i == 0 ? null : 40,
          'fuelQuantity': 5,
          'totalCost': 10,
          'fuelType': 'petrol',
          'date': DateTime(2026, 1, i + 1).toIso8601String(),
        },
    ]);
    await storage.setJsonList(StorageKeys.maintenance('bike'), [
      for (var i = 0; i < 20; i++)
        {
          'id': 'service-$i',
          'bikeId': 'bike',
          'odometer': 1000 + i * 100,
          'type': MaintenanceType.values[i % 8].name,
          'date': DateTime(2026, 1, i + 1).toIso8601String(),
        },
    ]);
    Get.put<LocalStorageService>(storage, permanent: true);
    InitialBinding().dependencies();
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
        home: const HomeShellView(),
      ),
    );
    await tester.pumpAndSettle();

    const tabs = ['Today', 'Service', 'Log', 'Insights'];
    final savedOffsets = <String, double>{};
    Finder verticalScroll() => find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first;
    double offset() =>
        tester.state<ScrollableState>(verticalScroll()).position.pixels;
    Future<void> selectTab(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(AppFloatingNavigation),
          matching: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.label == label,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    for (var i = 0; i < tabs.length; i++) {
      final tab = tabs[i];
      await selectTab(tab);
      expect(
        offset(),
        0,
        reason: '$tab should start at the top on its first visit',
      );
      await tester.drag(verticalScroll(), Offset(0, -160.0 - i * 35));
      await tester.pumpAndSettle();
      savedOffsets[tab] = offset();
      expect(offset(), greaterThan(0), reason: '$tab did not scroll');
    }

    for (final tab in [...tabs.reversed, ...tabs]) {
      await selectTab(tab);
      expect(
        offset(),
        closeTo(savedOffsets[tab]!, 1),
        reason: '$tab lost its position after switching tabs',
      );
    }

    // Chart panning must restore independently from the Insights page itself.
    await selectTab('Insights');
    final chart = find.byKey(const PageStorageKey('trend-scroll-mileage'));
    await tester.scrollUntilVisible(chart, 150, scrollable: verticalScroll());
    await tester.pumpAndSettle();
    final insightsOffset = offset();
    Finder chartScroll() =>
        find.descendant(of: chart, matching: find.byType(Scrollable));
    final chartPosition = tester.state<ScrollableState>(chartScroll()).position;
    expect(chartPosition.maxScrollExtent, greaterThan(100));
    chartPosition.jumpTo(100);
    await tester.pumpAndSettle();
    await selectTab('Today');
    await selectTab('Insights');
    expect(offset(), closeTo(insightsOffset, 1));
    expect(
      tester.state<ScrollableState>(chartScroll()).position.pixels,
      closeTo(100, 1),
    );
  });
}

class _MemoryStorage extends LocalStorageService {
  final Map<String, String> _values = {};

  @override
  String? getString(String key) => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }
}
