import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/bindings/initial_binding.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_chart.dart';
import 'package:motomileage/app/design_system/components/app_equal_height_grid.dart';
import 'package:motomileage/app/design_system/components/app_settings_section.dart';
import 'package:motomileage/app/design_system/components/app_surface.dart';
import 'package:motomileage/app/design_system/tokens/app_metrics.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/bike_form_view.dart';
import 'package:motomileage/app/views/widgets/summary_card.dart';

void main() {
  testWidgets(
    'standard surfaces share a content inset without doubled padding',
    (tester) async {
      for (final panel in <Widget>[
        const AppSurface(
          child: SizedBox(
            key: ValueKey('content'),
            width: double.infinity,
            height: 16,
          ),
        ),
        const AppSettingsSection(
          title: 'Section',
          icon: Icons.settings,
          children: [
            SizedBox(
              key: ValueKey('content'),
              width: double.infinity,
              height: 16,
            ),
          ],
        ),
        const AppChartCard(
          title: 'Chart',
          icon: Icons.show_chart,
          surface: Colors.white,
          foreground: Colors.black,
          child: SizedBox(
            key: ValueKey('content'),
            width: double.infinity,
            height: 16,
          ),
        ),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
            home: Scaffold(
              body: Padding(
                padding: AppInsets.page,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [panel],
                ),
              ),
            ),
          ),
        );
        final surface = tester.getRect(find.byType(AppSurface));
        final content = tester.getRect(find.byKey(const ValueKey('content')));
        expect(surface.left, AppSpacing.screenPadding);
        expect(content.left - surface.left, AppSpacing.cardPadding);
        expect(surface.right - content.right, AppSpacing.cardPadding);
        expect(surface.bottom - content.bottom, AppSpacing.cardPadding);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('metric values align with or without an information button', (
    tester,
  ) async {
    for (final scale in [1.0, 1.5]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: Padding(
              padding: AppInsets.page,
              child: AppEqualHeightGrid(
                crossAxisCount: 2,
                children: [
                  const SummaryCard(title: 'Fuel Cost', value: 'BDT 100'),
                  SummaryCard(
                    title: 'Avg Cost / Distance',
                    value: 'BDT 200',
                    onInfoTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('BDT 100')).dy,
        closeTo(tester.getTopLeft(find.text('BDT 200')).dy, 0.01),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('form fields share the page gutter and use a single field gap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Get.put<LocalStorageService>(_MemoryStorage(), permanent: true);
    InitialBinding().dependencies();
    addTearDown(() => Get.reset());
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
        home: const BikeFormView(),
      ),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    for (var index = 0; index < 3; index++) {
      final current = tester.getRect(fields.at(index));
      final next = tester.getRect(fields.at(index + 1));
      expect(current.left, AppSpacing.screenPadding + AppSpacing.cardPadding);
      expect(next.top - current.bottom, closeTo(AppSpacing.fieldGap, 0.01));
    }
    expect(tester.takeException(), isNull);
  });
}

class _MemoryStorage extends LocalStorageService {
  @override
  Future<void> remove(String key) async {}
}
