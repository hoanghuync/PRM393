import 'package:intl/intl.dart';

class MoneyFormatter {
  static final _vnd = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'VND ',
    decimalDigits: 0,
  );
  static String vnd(double value) => _vnd.format(value);
  static String rating(double value) => value.toStringAsFixed(1);
}
