import 'package:intl/intl.dart';

class DateUtilsWib {
  // WIB is UTC+7
  static const Duration wibOffset = Duration(hours: 7);

  /// Convert DateTime or ISO string to WIB DateTime
  static DateTime toWib(dynamic date) {
    if (date == null) return DateTime.now().toUtc().add(wibOffset);
    DateTime dt;
    if (date is DateTime) {
      dt = date;
    } else if (date is String) {
      dt = DateTime.tryParse(date) ?? DateTime.now();
    } else {
      return DateTime.now().toUtc().add(wibOffset);
    }

    // Convert to UTC, then add 7 hours for WIB
    final utc = dt.isUtc ? dt : dt.toUtc();
    return utc.add(wibOffset);
  }

  /// Format as "Senin, 10 Nov 2026"
  static String formatShortDate(dynamic date) {
    final wib = toWib(date);
    try {
      return DateFormat('EEE, d MMM yyyy', 'id_ID').format(wib);
    } catch (_) {
      return DateFormat('yyyy-MM-dd').format(wib);
    }
  }

  /// Format as "Senin, 10 November 2026"
  static String formatFullDate(dynamic date) {
    final wib = toWib(date);
    try {
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(wib);
    } catch (_) {
      return DateFormat('yyyy-MM-dd').format(wib);
    }
  }

  /// Format as "07:30 WIB"
  static String formatTime(dynamic date) {
    final wib = toWib(date);
    return '${DateFormat('HH:mm').format(wib)} WIB';
  }

  /// Format as "10 Nov 2026, 07:30 WIB"
  static String formatDateTime(dynamic date) {
    final wib = toWib(date);
    try {
      return '${DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(wib)} WIB';
    } catch (_) {
      return '${DateFormat('yyyy-MM-dd HH:mm').format(wib)} WIB';
    }
  }

  /// Format as "10/11/2026"
  static String formatIsoDateOnly(dynamic date) {
    final wib = toWib(date);
    return DateFormat('yyyy-MM-dd').format(wib);
  }

  /// Returns true if date is today in WIB
  static bool isTodayWib(dynamic date) {
    final wib = toWib(date);
    final nowWib = DateTime.now().toUtc().add(wibOffset);
    return wib.year == nowWib.year &&
        wib.month == nowWib.month &&
        wib.day == nowWib.day;
  }
}

