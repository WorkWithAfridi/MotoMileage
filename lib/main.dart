import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/app.dart';
import 'app/bindings/initial_binding.dart';
import 'app/services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final family in ['Inter', 'Manrope']) {
      final license = await rootBundle.loadString(
        'assets/fonts/${family.toLowerCase()}/OFL.txt',
      );
      yield LicenseEntryWithLineBreaks([family], license);
    }
  });
  final storage = await LocalStorageService().init();
  Get.put<LocalStorageService>(storage, permanent: true);

  InitialBinding().dependencies();
  runApp(const MotoMileageApp());
}
