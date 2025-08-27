import 'package:intl/intl.dart';

class DateUtil {
  static String formatYyyyMmDdToLongMonthDayYear(String dateStringYyyyMmDd) {
    if (dateStringYyyyMmDd.isEmpty) {
      return '';
    }
    try {
      final inputFormat = DateFormat('yyyy-MM-dd');
      final dateTime = inputFormat.parseStrict(dateStringYyyyMmDd);
      final outputFormat = DateFormat('MMM d, yyyy');
      return outputFormat.format(dateTime);
    } catch (e) {
      return dateStringYyyyMmDd;
    }
  }
}