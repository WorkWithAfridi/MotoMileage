import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/theme/app_palette.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/widgets/app_dropdown_form_field.dart';

void main() {
  Widget harness(
    Widget field, {
    AppThemePreset preset = AppThemePreset.lavenderBloom,
    double scale = 1,
    double width = 280,
  }) => MaterialApp(
    theme: AppTheme.fromPreset(preset),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 32),
          child: SizedBox(width: width, child: field),
        ),
      ),
    ),
  );
  const items = [
    DropdownMenuItem(value: 'liters', child: Text('Liters')),
    DropdownMenuItem(value: 'gallons', child: Text('Gallons')),
    DropdownMenuItem(
      value: 'disabled',
      enabled: false,
      child: Text('Unavailable'),
    ),
  ];
  final popup = find.byKey(const ValueKey('dropdown-popup'));
  Finder option(String text) =>
      find.descendant(of: popup, matching: find.text(text));

  testWidgets(
    'selection is highlighted, disabled options stay disabled and cancellation is inert',
    (tester) async {
      for (final preset in [
        AppThemePreset.arcticBlue,
        AppThemePreset.lavenderBloom,
        AppThemePreset.lavenderNight,
      ]) {
        String? selected;
        var changes = 0;
        await tester.pumpWidget(
          harness(
            AppDropdownFormField<String>(
              initialValue: 'liters',
              decoration: const InputDecoration(labelText: 'Fuel Unit'),
              items: items,
              onChanged: (value) {
                selected = value;
                changes++;
              },
            ),
            preset: preset,
          ),
        );
        await tester.tap(find.byType(InputDecorator));
        await tester.pumpAndSettle();
        expect(popup, findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
        expect(
          tester.widget<InputDecorator>(find.byType(InputDecorator)).isFocused,
          isTrue,
        );
        final panel = tester.widget<Material>(popup);
        expect(panel.elevation, 0);
        final palette = AppTheme.fromPreset(preset).extension<AppPalette>()!;
        expect(panel.color, isNot(palette.background));
        expect(
          (panel.shape! as RoundedRectangleBorder).side.width,
          greaterThan(0),
        );
        await tester.tap(option('Unavailable'));
        await tester.pumpAndSettle();
        expect(popup, findsOneWidget);
        expect(changes, 0);
        await tester.tap(option('Gallons'));
        await tester.pumpAndSettle();
        expect(selected, 'gallons');
        expect(changes, 1);
        expect(find.text('Gallons'), findsOneWidget);
        await tester.tap(find.byType(InputDecorator));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(popup, findsNothing);
        expect(changes, 1);
        expect(find.text('Gallons'), findsOneWidget);
        expect(tester.takeException(), isNull);
        // Reset field state before testing the next palette.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('keyboard users can open and choose without touching the field', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      harness(
        AppDropdownFormField<String>(
          initialValue: 'liters',
          items: items,
          decoration: const InputDecoration(labelText: 'Fuel Unit'),
          onChanged: (value) => selected = value,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(popup, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, 'gallons');
    expect(popup, findsNothing);
  });

  testWidgets(
    'nullable choices are selectable while validation and reset stay intact',
    (tester) async {
      final formKey = GlobalKey<FormState>();
      String? selected = 'initial';
      var changes = 0;
      await tester.pumpWidget(
        harness(
          Form(
            key: formKey,
            child: AppDropdownFormField<String?>(
              initialValue: 'liters',
              decoration: const InputDecoration(labelText: 'Fuel Type'),
              validator: (value) => value == null ? 'Required' : null,
              items: const [
                DropdownMenuItem<String?>(value: null, child: Text('None')),
                DropdownMenuItem<String?>(
                  value: 'liters',
                  child: Text('Liters'),
                ),
              ],
              onChanged: (value) {
                selected = value;
                changes++;
              },
            ),
          ),
        ),
      );
      await tester.tap(find.byType(InputDecorator));
      await tester.pumpAndSettle();
      await tester.tap(option('None'));
      await tester.pumpAndSettle();
      expect(selected, isNull);
      expect(changes, 1);
      expect(find.text('None'), findsOneWidget);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsOneWidget);
      formKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(find.text('Liters'), findsOneWidget);
      expect(find.text('Required'), findsNothing);
    },
  );

  testWidgets('controlled updates and custom selected labels stay in sync', (
    tester,
  ) async {
    var value = 'liters';
    var changes = 0;
    late StateSetter update;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return AppDropdownFormField<String>(
              initialValue: value,
              items: items,
              selectedItemBuilder: (_) => const [
                Text('L'),
                Text('gal'),
                Text('Unavailable'),
              ],
              onChanged: (_) => changes++,
            );
          },
        ),
      ),
    );
    expect(find.text('L'), findsOneWidget);
    update(() => value = 'gallons');
    await tester.pumpAndSettle();
    expect(find.text('gal'), findsOneWidget);
    expect(changes, 0);
    await tester.tap(find.byType(InputDecorator));
    await tester.pumpAndSettle();
    expect(option('Gallons'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(changes, 0);
  });

  testWidgets('disabled and empty fields do not open', (tester) async {
    for (var index = 0; index < 3; index++) {
      await tester.pumpWidget(
        harness(
          AppDropdownFormField<String>(
            initialValue: index == 1 ? null : 'liters',
            items: index == 1 ? const [] : items,
            decoration: InputDecoration(
              labelText: 'Fuel Unit',
              enabled: index != 2,
            ),
            onChanged: index == 0 ? null : (_) {},
          ),
        ),
      );
      expect(
        tester
            .widget<InputDecorator>(find.byType(InputDecorator))
            .decoration
            .enabled,
        isFalse,
      );
      await tester.tap(find.byType(InputDecorator));
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'narrow fields open readable menus and scroll to the selected long label',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        harness(
          AppDropdownFormField<int>(
            initialValue: 14,
            decoration: const InputDecoration(labelText: 'Maintenance Type'),
            items: [
              for (var index = 0; index < 15; index++)
                DropdownMenuItem(
                  value: index,
                  child: Text('Service option $index with a longer label'),
                ),
            ],
            onChanged: (_) {},
          ),
          width: 132,
          scale: 1.5,
        ),
      );
      await tester.tap(find.byType(InputDecorator));
      await tester.pumpAndSettle();
      final rect = tester.getRect(popup);
      expect(rect.width, greaterThanOrEqualTo(240));
      expect(rect.left, greaterThanOrEqualTo(16));
      expect(rect.right, lessThanOrEqualTo(304));
      final selected = tester.getRect(
        option('Service option 14 with a longer label'),
      );
      expect(selected.top, greaterThan(rect.top));
      expect(selected.bottom, lessThanOrEqualTo(rect.bottom));
      expect(tester.takeException(), isNull);
    },
  );
}
