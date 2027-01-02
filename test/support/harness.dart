import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:motomileage/app/bindings/initial_binding.dart';
import 'package:motomileage/app/controllers/app_data_controller.dart';
import 'package:motomileage/app/localization/app_translations.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/theme/app_theme.dart';

/// The app's real bindings on in-memory storage.
LocalStorageService bindApp() {
  Get.reset();
  final storage = LocalStorageService.memory();
  Get.put<LocalStorageService>(storage, permanent: true);
  InitialBinding().dependencies();
  return storage;
}

Future<void> loadDemo() => Get.find<AppDataController>().loadDemoData();

/// Loads the shipped font instead of the test runner's square one.
Future<void> loadFonts() async {
  await initializeDateFormatting();
  await (FontLoader(
    'Inter',
  )..addFont(rootBundle.load('assets/fonts/inter/Inter-Variable.ttf'))).load();
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final bytes = icons.readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(390, 844),
  double textScale = 1,
  Brightness brightness = Brightness.light,
  String language = 'en',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Get.locale = Locale(language);
  // GetX keeps one global navigator; without this the previous home stays.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    RepaintBoundary(
      child: GetMaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.forBrightness(brightness),
        translations: AppTranslations(),
        locale: Locale(language),
        supportedLocales: AppTranslations.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await settle(tester);
}

/// Lets the debounced reminder and widget sync run, so no timer is left over.
Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

/// Scrolls the first vertical list to its end, checking every step.
Future<void> scrollThrough(WidgetTester tester, String reason) async {
  final lists = find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  );
  expect(tester.takeException(), isNull, reason: reason);
  if (lists.evaluate().isEmpty) return;
  final position = tester.state<ScrollableState>(lists.first).position;
  for (var offset = 0.0; offset < position.maxScrollExtent;) {
    offset += 500;
    position.jumpTo(offset.clamp(0, position.maxScrollExtent));
    await tester.pump();
    expect(tester.takeException(), isNull, reason: '$reason at $offset');
  }
}

/// Saves what is on screen to `build/screens/<name>.png`.
Future<void> capture(
  WidgetTester tester,
  String name, {
  double pixelRatio = 1.5,
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/screens/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}
