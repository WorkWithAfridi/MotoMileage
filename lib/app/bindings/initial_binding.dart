import 'package:get/get.dart';

import '../controllers/app_data_controller.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/records_controller.dart';
import '../controllers/settings_controller.dart';
import '../repositories/bike_repository.dart';
import '../repositories/fuel_repository.dart';
import '../repositories/maintenance_repository.dart';
import '../repositories/records_repository.dart';
import '../repositories/settings_repository.dart';
import '../services/backup_service.dart';
import '../services/csv_export_service.dart';
import '../services/demo_data_service.dart';
import '../services/home_widget_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../services/service_record_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => BikeRepository(Get.find<LocalStorageService>()),
      fenix: true,
    );
    Get.lazyPut(
      () => FuelRepository(Get.find<LocalStorageService>()),
      fenix: true,
    );
    Get.lazyPut(
      () => MaintenanceRepository(Get.find<LocalStorageService>()),
      fenix: true,
    );
    Get.lazyPut(
      () => RecordsRepository(Get.find<LocalStorageService>()),
      fenix: true,
    );
    Get.lazyPut(
      () => SettingsRepository(Get.find<LocalStorageService>()),
      fenix: true,
    );

    Get.lazyPut(
      () => BackupService(Get.find<LocalStorageService>()),
      fenix: true,
    );
    Get.lazyPut(() => CsvExportService(), fenix: true);
    Get.lazyPut(() => NotificationService(), fenix: true);
    Get.lazyPut(() => HomeWidgetService(), fenix: true);
    Get.lazyPut(() => ServiceRecordService(), fenix: true);
    Get.lazyPut(
      () => DemoDataService(Get.find<LocalStorageService>()),
      fenix: true,
    );

    Get.put(
      SettingsController(Get.find<SettingsRepository>()),
      permanent: true,
    );
    Get.put(
      BikeController(
        Get.find<BikeRepository>(),
        Get.find<SettingsController>(),
      ),
      permanent: true,
    );
    Get.put(
      FuelController(Get.find<FuelRepository>(), Get.find<BikeController>()),
      permanent: true,
    );
    Get.put(
      MaintenanceController(
        Get.find<MaintenanceRepository>(),
        Get.find<BikeController>(),
      ),
      permanent: true,
    );
    Get.put(
      RecordsController(
        Get.find<RecordsRepository>(),
        Get.find<BikeController>(),
      ),
      permanent: true,
    );
    Get.put(
      DashboardController(
        bikes: Get.find<BikeController>(),
        fuel: Get.find<FuelController>(),
        maintenance: Get.find<MaintenanceController>(),
        records: Get.find<RecordsController>(),
      ),
      permanent: true,
    );
    Get.put(
      AppDataController(
        storage: Get.find<LocalStorageService>(),
        backup: Get.find<BackupService>(),
        demo: Get.find<DemoDataService>(),
        notifications: Get.find<NotificationService>(),
        widgets: Get.find<HomeWidgetService>(),
        settings: Get.find<SettingsController>(),
        bikes: Get.find<BikeController>(),
        fuel: Get.find<FuelController>(),
        maintenance: Get.find<MaintenanceController>(),
        records: Get.find<RecordsController>(),
        dashboard: Get.find<DashboardController>(),
      ),
      permanent: true,
    );
  }
}
