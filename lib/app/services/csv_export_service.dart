import 'package:intl/intl.dart';

import '../localization/app_translations.dart';
import '../models/fuel_log_entry.dart';

class CsvExportService {
  String buildFuelLogsCsv(List<FuelLogEntry> entries) {
    final headers = [
      'Date',
      'Odometer',
      'Fuel Quantity',
      'Total Cost',
      'Mileage',
      'Fuel Type',
      'Station Name',
      'Notes',
      'Full tank',
      'Missed one',
    ].map((header) => header.tx).toList();

    final rows = <String>[headers.join(',')];
    final formatter = DateFormat('yyyy-MM-dd HH:mm');

    for (final entry in entries) {
      rows.add(
        [
          _escape(formatter.format(entry.date)),
          entry.odometer.toString(),
          entry.fuelQuantity.toString(),
          entry.totalCost.toString(),
          entry.mileage?.toString() ?? '',
          entry.fuelType?.name.toUpperCase().tx ?? '',
          _escape(entry.stationName ?? ''),
          _escape(entry.notes ?? ''),
          entry.isFullTank ? '1' : '0',
          entry.missedPrevious ? '1' : '0',
        ].join(','),
      );
    }

    return rows.join('\n');
  }

  String _escape(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
