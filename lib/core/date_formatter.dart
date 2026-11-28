import 'package:intl/intl.dart';

/// Shared date and timestamp formatting helpers.
abstract final class AppDateFormatter {
  static final DateFormat _shortDate = DateFormat('dd-MM-yyyy');
  static final DateFormat _shortNavDate = DateFormat('dd MMM');
  static final DateFormat _timestamp = DateFormat('dd MMM yyyy, hh:mm a');

  static String formatShortDate(DateTime date) => _shortDate.format(date);

  static String formatShortNavDate(DateTime date) => _shortNavDate.format(date);

  static String formatTimestamp(DateTime date) => _timestamp.format(date);
}
