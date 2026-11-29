import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/settings_controller.dart';
import 'package:motomileage/app/design_system/theme/app_palette.dart';
import 'package:motomileage/app/models/bike.dart';
import 'package:motomileage/app/repositories/bike_repository.dart';
import 'package:motomileage/app/repositories/settings_repository.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/widgets/bike_selector_menu.dart';

void main() {
  late BikeController controller;
  late GlobalKey anchor;
  String? selection;

  setUp(() {
    final storage = LocalStorageService();
    controller = BikeController(
      BikeRepository(storage),
      SettingsController(SettingsRepository(storage)),
    );
    controller.bikes.addAll([
      for (var i = 0; i < 20; i++)
        Bike(
          id: 'bike-$i',
          name: 'City Ride $i with a longer nickname',
          manufacturer: 'Yamaha',
          model: 'R15M $i',
          distanceUnit: DistanceUnit.km,
          fuelUnit: FuelUnit.liters,
          createdAt: DateTime(2026),
        ),
    ]);
    controller.activeBikeId.value = 'bike-0';
    anchor = GlobalKey();
    selection = 'pending';
  });

  Widget harness(
    AppThemePreset preset, {
    bool bottom = false,
    double scale = 1,
  }) => MaterialApp(
    theme: AppTheme.fromPreset(preset),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: Builder(
      builder: (context) => Scaffold(
        body: Align(
          alignment: bottom ? Alignment.bottomRight : Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: TextButton(
              key: anchor,
              onPressed: () async => selection = await showBikeSelectorMenu(
                context: context,
                anchorKey: anchor,
                bikeController: controller,
                activeBikeId: controller.activeBikeId.value,
              ),
              child: const Text('My motorcycle'),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets(
    'picker distinguishes selection, separates labels and returns the chosen bike',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final preset in [
        AppThemePreset.arcticBlue,
        AppThemePreset.lavenderBloom,
        AppThemePreset.lavenderNight,
      ]) {
        await tester.pumpWidget(harness(preset));
        await tester.tap(find.text('My motorcycle'));
        await tester.pumpAndSettle();
        final popup = find.byKey(const ValueKey('bike-picker-popup'));
        expect(find.text('Switch motorcycle'), findsOneWidget);
        expect(find.text('Yamaha · R15M 0'), findsOneWidget);
        expect(find.text('City Ride 0 with a longer nickname'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
        final material = tester.widget<Material>(popup);
        expect(material.elevation, 0);
        expect(
          (material.shape! as RoundedRectangleBorder).side.width,
          greaterThan(0),
        );
        final palette = AppTheme.fromPreset(preset).extension<AppPalette>()!;
        expect(material.color, isNot(palette.background));
        final selectedText = find.text(controller.bikes.first.name);
        final semantics = tester.widget<Semantics>(
          find
              .ancestor(
                of: selectedText,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Semantics && widget.properties.selected == true,
                ),
              )
              .first,
        );
        expect(semantics.properties.selected, isTrue);
        expect(
          tester.getTopLeft(popup).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(find.byKey(anchor)).dy + 8),
        );
        await tester.tap(find.text('Yamaha · R15M 1'));
        await tester.pumpAndSettle();
        expect(selection, 'bike-1');
        expect(
          controller.activeBikeId.value,
          'bike-0',
          reason: 'Caller owns selection persistence',
        );
        expect(popup, findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'long lists scroll under a fixed header and close without selection',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        harness(AppThemePreset.lavenderNight, scale: 1.5),
      );
      await tester.tap(find.text('My motorcycle'));
      await tester.pumpAndSettle();
      final headerTop = tester.getTopLeft(find.text('Switch motorcycle'));
      await tester.scrollUntilVisible(
        find.text(controller.bikes.last.name),
        180,
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Switch motorcycle')), headerTop);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(selection, isNull);
      await tester.tap(find.text('My motorcycle'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 630));
      await tester.pumpAndSettle();
      expect(selection, isNull);
      expect(find.text('Switch motorcycle'), findsNothing);
    },
  );

  testWidgets('picker opens above low anchors and stays within screen bounds', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness(AppThemePreset.arcticBlue, bottom: true));
    await tester.tap(find.text('My motorcycle'));
    await tester.pumpAndSettle();
    final rect = tester.getRect(
      find.byKey(const ValueKey('bike-picker-popup')),
    );
    expect(
      rect.bottom,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(anchor)).dy - 8),
    );
    expect(rect.left, greaterThanOrEqualTo(16));
    expect(rect.right, lessThanOrEqualTo(304));
    expect(rect.top, greaterThanOrEqualTo(16));
    expect(tester.takeException(), isNull);
  });
}
