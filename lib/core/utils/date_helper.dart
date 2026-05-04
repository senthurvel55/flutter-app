import 'package:intl/intl.dart';

class DateHelper {
  static String getToday(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  static String getElapsedTime(DateTime? startTime) {
    if (startTime == null) return "00:00:00";
    final diff = DateTime.now().difference(startTime);
    final h = diff.inHours.toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return "$h:$m:$s";
  }

  static String getDateFormatting(DateTime? date) {
    if (date == null) return "--";
    return DateFormat('dd-MM-yyyy').format(date);
  }
}
