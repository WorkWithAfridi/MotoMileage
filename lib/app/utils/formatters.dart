import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../models/app_settings.dart';

class AppFormatters {
  static String? get _locale => Get.locale?.toLanguageTag();

  static String number(double value, {int precision = 2}) {
    return NumberFormat.decimalPattern(
      _locale,
    ).format(double.parse(value.toStringAsFixed(precision)));
  }

  static String count(int value) =>
      NumberFormat.decimalPattern(_locale).format(value);

  static String date(DateTime value) => DateFormat.yMMMd(_locale).format(value);

  static String dayAndMonth(DateTime value) =>
      DateFormat.MMMd(_locale).format(value);

  static String month(DateTime value) =>
      DateFormat.yMMMM(_locale).format(value);

  static String shortMonth(DateTime value) =>
      DateFormat.MMM(_locale).format(value);

  static String money(AppSettings settings, double value, {int? precision}) =>
      '${settings.currencySymbol} '
      '${number(value, precision: precision ?? settings.decimalPrecision)}';

  /// Whole amounts for totals, where cents only add noise.
  static String roughMoney(AppSettings settings, double value) =>
      money(settings, value, precision: value.abs() < 10 ? null : 0);

  /// Editable text for a number field: no grouping, no trailing zeros.
  static String input(double? value, {int precision = 3}) {
    if (value == null) return '';
    final fixed = value.toStringAsFixed(precision);
    return fixed.contains('.')
        ? fixed.replaceFirst(RegExp(r'\.?0+$'), '')
        : fixed;
  }

  /// Reads what a rider types: "1,234.5", "4,2" and "4.2" all work.
  static double? parse(String? raw) {
    var text = (raw ?? '').trim().replaceAll(' ', '');
    if (text.isEmpty) return null;
    final commas = ','.allMatches(text).length;
    if (commas == 1 && !text.contains('.')) {
      final decimals = text.length - text.indexOf(',') - 1;
      text = text.replaceAll(',', decimals == 3 ? '' : '.');
    } else {
      text = text.replaceAll(',', '');
    }
    final value = double.tryParse(text);
    return value != null && value.isFinite && value >= 0 ? value : null;
  }
}
