import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/bindings/initial_binding.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/fuel_controller.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/bike_form_view.dart';
import 'package:motomileage/app/views/home_shell_view.dart';
import 'package:motomileage/app/views/onboarding_view.dart';

void main() {
  late _MemoryStorage storage;
  setUp(() {
    Get.reset();
    storage = _MemoryStorage();
    Get.put<LocalStorageService>(storage, permanent: true);
    InitialBinding().dependencies();
  });
  tearDown(() => Get.reset());

  Future<void> open(WidgetTester tester, {Widget? home}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
        home: home ?? const OnboardingView(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  Future<void> last(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await next(tester);
    }
    expect(find.text('4 / 4'), findsOneWidget);
  }

  testWidgets('skip persists completion and opens an empty garage', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('1 / 4'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(storage.getBool(StorageKeys.onboardingSeen), isTrue);
    expect(find.byType(HomeShellView), findsOneWidget);
    expect(find.byType(BikeFormView), findsNothing);
    expect(Get.find<BikeController>().bikes, isEmpty);
    expect(Get.find<FuelController>().entries, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back and swipe retain progress; final action opens bike setup', (
    tester,
  ) async {
    await open(tester);
    await next(tester);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 4'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-350, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 4'), findsOneWidget);
    await next(tester);
    await next(tester);
    await tester.tap(find.text('Add Bike'));
    await tester.pumpAndSettle();
    expect(storage.getBool(StorageKeys.onboardingSeen), isTrue);
    expect(find.byType(BikeFormView), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(HomeShellView), findsOneWidget);
    expect(Get.find<BikeController>().bikes, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explore first enters home without creating data', (
    tester,
  ) async {
    await open(tester);
    await last(tester);
    await tester.tap(find.text('Explore first'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeShellView), findsOneWidget);
    expect(find.byType(BikeFormView), findsNothing);
    expect(storage.getBool(StorageKeys.onboardingSeen), isTrue);
    expect(Get.find<BikeController>().bikes, isEmpty);
  });

  testWidgets(
    'replay closes to its original route without changing completion',
    (tester) async {
      await storage.setBool(StorageKeys.onboardingSeen, true);
      await Get.find<BikeController>().addBike(
        name: 'Existing Bike',
        manufacturer: 'Honda',
        model: 'CB',
      );
      final originalBikes = storage.getString(StorageKeys.bikes);
      await open(
        tester,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => const OnboardingView(isReplay: true),
                ),
              ),
              child: const Text('Replay tour'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Replay tour'));
      await tester.pumpAndSettle();
      await last(tester);
      expect(find.text('Add Bike'), findsNothing);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Replay tour'), findsOneWidget);
      expect(find.byType(OnboardingView), findsNothing);
      expect(storage.getBool(StorageKeys.onboardingSeen), isTrue);
      expect(storage.getString(StorageKeys.bikes), originalBikes);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('existing garage finishes without another bike form', (
    tester,
  ) async {
    await Get.find<BikeController>().addBike(
      name: 'Existing Bike',
      manufacturer: 'Honda',
      model: 'CB',
    );
    await open(tester);
    await last(tester);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeShellView), findsOneWidget);
    expect(find.byType(BikeFormView), findsNothing);
    expect(Get.find<BikeController>().bikes.single.name, 'Existing Bike');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'all steps fit compact screens with large text and reduced motion',
    (tester) async {
      await open(tester);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.fromPreset(AppThemePreset.lavenderNight),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.5),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: const OnboardingView(),
        ),
      );
      await tester.pumpAndSettle();
      for (var index = 0; index < 4; index++) {
        expect(find.text('${index + 1} / 4'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final action = find.text(index == 3 ? 'Add Bike' : 'Next');
        expect(action.hitTestable(), findsOneWidget);
        if (index < 3) await next(tester);
      }
      expect(find.text('Explore first').hitTestable(), findsOneWidget);
    },
  );
}

class _MemoryStorage extends LocalStorageService {
  final Map<String, String> _values = {};
  @override
  String? getString(String key) => _values[key];
  @override
  Future<void> setString(String key, String value) async =>
      _values[key] = value;
  @override
  bool? getBool(String key) =>
      _values[key] == null ? null : _values[key] == '1';
  @override
  Future<void> remove(String key) async => _values.remove(key);
}
