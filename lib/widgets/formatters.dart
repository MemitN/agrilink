import 'package:intl/intl.dart';

/// Formats whole Kenyan shilling amounts as "KSh 50,000".
String formatKsh(int amount) {
  final formatter = NumberFormat('#,##0', 'en_US');
  return 'KSh ${formatter.format(amount)}';
}

/// Formats a coordinate to 2 decimal places, e.g. "-0.68".
String formatCoord(double value) => value.toStringAsFixed(2);

/// Formats a quantity, trimming a trailing ".0" for whole numbers.
String formatQuantity(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(1);
}
