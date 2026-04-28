import 'package:intl/intl.dart';

class AppFormatters {
  static String dayHour(DateTime value) {
    try {
      return DateFormat('EEE, d MMM - HH:mm', 'pt_BR').format(value);
    } catch (_) {
      return DateFormat('EEE, d MMM - HH:mm').format(value);
    }
  }

  static String currency(double value) {
    if (value <= 0) return 'Gratis';
    try {
      return NumberFormat.currency(
        locale: 'pt_BR',
        symbol: 'R\$',
        decimalDigits: 0,
      ).format(value);
    } catch (_) {
      return 'R\$ ${value.toStringAsFixed(0)}';
    }
  }
}
