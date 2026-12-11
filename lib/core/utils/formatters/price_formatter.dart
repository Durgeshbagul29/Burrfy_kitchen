import 'package:intl/intl.dart';

class PriceFormatter {
  PriceFormatter._();

  static final _whole =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _decimal =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  static String format(num value) =>
      value == value.roundToDouble() ? _whole.format(value) : _decimal.format(value);
}
