import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/controllers/app_data_controller.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/dashboard_controller.dart';
import 'package:motomileage/app/controllers/fuel_controller.dart';
import 'package:motomileage/app/controllers/maintenance_controller.dart';
import 'package:motomileage/app/controllers/records_controller.dart';
import 'package:motomileage/app/models/app_settings.dart';
import 'package:motomileage/app/models/maintenance_entry.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/services/service_record_service.dart';
import 'package:motomileage/app/views/fuel_entry_form_view.dart';
import 'package:motomileage/app/views/home_shell_view.dart';
import 'package:motomileage/app/views/maintenance_form_view.dart';
import 'package:motomileage/app/views/settings_view.dart';

import 'support/harness.dart';

/// What a rider does, on the real bindings with in-memory storage.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LocalStorageService storage;

  setUpAll(loadFonts);
  setUp(() => storage = bindApp());
  tearDown(Get.reset);

  /// Forms close themselves, so they need a page underneath.
  Future<void> openForm(WidgetTester tester, Widget form) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => form)),
            child: const Text('open'),
          ),
        ),
      ),
      size: const Size(430, 1200),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String key, String value) =>
      tester.enterText(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(EditableText),
        ),
        value,
      );

  /// pumpAndSettle would wait until the message is gone again.
  Future<void> settleSnackBar(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('logging fuel works out the third number and saves', (
    tester,
  ) async {
    await loadDemo();
    final fuel = Get.find<FuelController>();
    final before = fuel.entries.length;
    final odometer = Get.find<DashboardController>().odometer! + 100;
    await openForm(tester, const FuelEntryFormView());
    await enter(tester, 'fuel-odometer', '${odometer.round()}');
    await enter(tester, 'fuel-quantity', '4');
    await enter(tester, 'fuel-total', '500');
    await tester.pumpAndSettle();
    final price = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('fuel-price')),
        matching: find.byType(EditableText),
      ),
    );
    expect(price.controller.text, '125');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.byType(FuelEntryFormView), findsNothing);
    expect(fuel.entries.length, before + 1);
    final entry = Get.find<DashboardController>().latestRefuel!;
    expect(entry.odometer, odometer.roundToDouble());
    expect(entry.totalCost, 500);
    expect(entry.mileage, closeTo(25, 0.5));
  });

  testWidgets('an empty fuel form stays open and explains itself', (
    tester,
  ) async {
    await loadDemo();
    final before = Get.find<FuelController>().entries.length;
    await openForm(tester, const FuelEntryFormView());
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.byType(FuelEntryFormView), findsOneWidget);
    expect(find.text('Required'), findsWidgets);
    expect(Get.find<FuelController>().entries.length, before);
  });

  testWidgets('a lower odometer asks first and can be corrected', (
    tester,
  ) async {
    await loadDemo();
    final before = Get.find<FuelController>().entries.length;
    await openForm(tester, const FuelEntryFormView());
    await enter(tester, 'fuel-odometer', '100');
    await enter(tester, 'fuel-quantity', '4');
    await enter(tester, 'fuel-total', '500');
    await tester.tap(find.text('Save'));
    // The save button spins until the question is answered.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Check the odometer'), findsOneWidget);
    await tester.tap(find.text('Go back'));
    await settle(tester);
    expect(find.byType(FuelEntryFormView), findsOneWidget);
    expect(Get.find<FuelController>().entries.length, before);
  });

  testWidgets('editing a service keeps every field it does not change', (
    tester,
  ) async {
    await loadDemo();
    final services = Get.find<MaintenanceController>();
    final original = services.entries.firstWhere((item) => item.cost != null);
    await openForm(tester, MaintenanceFormView(entry: original));
    await tester.tap(find.text('Save'));
    await settle(tester);
    final saved = services.entries.firstWhere((item) => item.id == original.id);
    expect(jsonEncode(saved.toMap()), jsonEncode(original.toMap()));
  });

  testWidgets('a due job is logged in one tap and can be undone', (
    tester,
  ) async {
    await loadDemo();
    final services = Get.find<MaintenanceController>();
    final before = services.entries.length;
    await pumpApp(tester, const HomeShellView());
    final row = find.byWidgetPredicate(
      (widget) => '${widget.key}'.contains('attention-'),
    );
    final due = row.evaluate().length;
    expect(due, greaterThan(0));
    await tester.tap(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is IconButton &&
                (widget.tooltip ?? '').startsWith('Mark '),
          )
          .first,
    );
    await settleSnackBar(tester);
    expect(services.entries.length, before + 1);
    expect(row.evaluate().length, due - 1);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(services.entries.length, before);
    expect(row.evaluate().length, due);
  });

  test('deleting a bike leaves none of its records behind', () async {
    await loadDemo();
    final bikes = Get.find<BikeController>();
    final id = bikes.activeBike!.id;
    expect(storage.getKeys().where((key) => key.contains(id)), isNotEmpty);
    await bikes.deleteBike(id);
    expect(storage.getKeys().where((key) => key.contains(id)), isEmpty);
    expect(bikes.activeBike, isNotNull);
  });

  test('a full backup of demo data restores to the same file', () async {
    await loadDemo();
    final data = Get.find<AppDataController>();
    final file = data.backup.exportBackupJson();
    await data.resetAll();
    expect(Get.find<BikeController>().bikes, isEmpty);
    await data.restoreBackup(data.backup.read(file));
    expect(data.backup.exportBackupJson(), file);
    expect(Get.find<RecordsController>().documents, isNotEmpty);
  });

  test('home widgets receive one complete snapshot', () async {
    final calls = <MethodCall>[];
    const channel = MethodChannel('com.workwithafridi.motomileage/home');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    await loadDemo();
    await Get.find<AppDataController>().sync();
    final snapshot =
        jsonDecode(calls.last.arguments as String) as Map<String, dynamic>;
    // The names WidgetStore.kt and WidgetRenderer.kt read.
    for (final key in [
      'themeMode', 'bike', 'odometer', 'average', 'mileageUnit', 'range', //
      'empty', 'noServices', 'noAverage', 'averageLabel', 'logFuel',
    ]) {
      expect(snapshot[key], isA<String>(), reason: key);
    }
    for (final theme in ['light', 'dark']) {
      expect(
        ((snapshot['colors'] as Map)[theme] as Map).keys,
        containsAll(['paper', 'ink', 'muted', 'rule', 'signal', 'signalText']),
      );
    }
    final service = (snapshot['services'] as List).first as Map;
    expect(service.keys, containsAll(['title', 'detail', 'progress']));
    expect(service['overdue'], isTrue);
  });

  test('an empty month shows the last one until there is a refuel', () async {
    await loadDemo();
    final fuel = Get.find<FuelController>();
    final latest = Get.find<DashboardController>().odometer!;
    final day = fuel.entries
        .map((entry) => entry.date)
        .reduce((a, b) => b.isAfter(a) ? b : a);
    final next = DateTime(day.year, day.month + 1, 2);
    final dashboard = DashboardController(
      bikes: Get.find<BikeController>(),
      fuel: fuel,
      maintenance: Get.find<MaintenanceController>(),
      records: Get.find<RecordsController>(),
      clock: () => next,
    );
    expect(dashboard.currentFigures.month, DateTime(day.year, day.month));
    expect(dashboard.currentFigures.refuels, greaterThan(0));

    await fuel.addEntry(
      odometer: latest + 100,
      fuelQuantity: 3,
      totalCost: 400,
      date: next,
    );
    expect(dashboard.currentFigures.month, DateTime(next.year, next.month));
    expect(dashboard.currentFigures.refuels, 1);
  });

  testWidgets('a widget request opens the fuel form once, from any page', (
    tester,
  ) async {
    await loadDemo();
    await pumpApp(tester, const HomeShellView());
    Future<void> request() async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'com.workwithafridi.motomileage/home',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('logFuel'),
        ),
        (_) {},
      );
      await settle(tester);
    }

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    expect(find.byType(SettingsView), findsOneWidget);
    await request();
    expect(find.byType(FuelEntryFormView), findsOneWidget);

    // A second request must not cover what is being typed.
    await request();
    await tester.pageBack();
    await settle(tester);
    expect(find.byType(FuelEntryFormView, skipOffstage: false), findsNothing);
    expect(find.byType(SettingsView), findsOneWidget);
  });

  testWidgets('the service record is a valid PDF that grows by page', (
    tester,
  ) async {
    await loadDemo();
    final bike = Get.find<BikeController>().activeBike!;
    Future<Uint8List> build(List<MaintenanceEntry> entries) async =>
        (await tester.runAsync(
          () => ServiceRecordService().build(
            bike: bike,
            entries: entries,
            odometer: 21843,
            settings: AppSettings.defaults.copyWith(currencySymbol: 'BDT'),
            now: DateTime(2027, 1, 2),
          ),
        ))!;
    int pages(Uint8List pdf) =>
        RegExp(r'/Type /Page /').allMatches(latin1.decode(pdf)).length;

    final entries = Get.find<MaintenanceController>().entries.toList();
    final short = await build(entries);
    expect(pages(await build(const [])), 1);
    expect(pages(short), 1);
    final long = await build([
      for (var i = 0; i < 40; i++)
        MaintenanceEntry(
          id: '$i',
          bikeId: bike.id,
          type: MaintenanceType.oilChange,
          odometer: 1000.0 + i,
          date: DateTime(2026, 1, 1 + i),
          notes: i == 3 ? 'long note ' * 400 : 'note',
        ),
    ]);
    expect(pages(long), greaterThan(2));

    // Every cross-reference must point at the object it names.
    final text = latin1.decode(long);
    final start = int.parse(
      RegExp(r'startxref\n(\d+)').firstMatch(text)!.group(1)!,
    );
    expect(text.substring(start, start + 4), 'xref');
    final offsets = RegExp(
      r'(\d{10}) 00000 n',
    ).allMatches(text.substring(start)).toList();
    for (var i = 0; i < offsets.length; i++) {
      final at = int.parse(offsets[i].group(1)!);
      expect(text.substring(at), startsWith('${i + 1} 0 obj'));
    }
    if (const bool.fromEnvironment('CAPTURE')) {
      File('build/screens/service_record.pdf')
        ..createSync(recursive: true)
        ..writeAsBytesSync(short);
    }
    await settle(tester);
  });
}
