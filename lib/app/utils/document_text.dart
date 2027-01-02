import '../localization/app_translations.dart';
import '../models/bike_document.dart';
import 'formatters.dart';

abstract final class DocumentText {
  static String expiry(BikeDocument document, DateTime now) {
    final days = document.daysLeft(now);
    if (days < 0) {
      return 'Expired on @date'.txParams({
        'date': AppFormatters.date(document.expiry),
      });
    }
    if (days == 0) return 'Expires today'.tx;
    if (days == 1) return 'Expires tomorrow'.tx;
    if (days <= 60) return 'Expires in @days days'.txParams({'days': days});
    return 'Expires on @date'.txParams({
      'date': AppFormatters.date(document.expiry),
    });
  }
}
