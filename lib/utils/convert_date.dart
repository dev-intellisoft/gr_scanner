import 'package:intl/intl.dart';

mixin ConvertDate {
  static DateFormat format = DateFormat('dd/MM/yyyy');

  /// dd/MM/yyyy -> DateTIme
  static DateTime convertDateToDateTime(String dateString) {
    DateTime dateTime = format.parse(dateString);
    return dateTime;
  }

  /// DateTIme -> dd/MM/yyyy
  static String convertDateTimeToDate(DateTime date) {
    String convertedDate = DateFormat('dd/MM/yyyy').format(date);
    return convertedDate;
  }
}