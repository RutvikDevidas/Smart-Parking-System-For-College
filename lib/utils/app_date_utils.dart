import 'package:intl/intl.dart';

class AppDateUtils {
  static String toFirestoreDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String prettyDate(String date) {
    return DateFormat('dd MMM yyyy').format(DateTime.parse(date));
  }
}
