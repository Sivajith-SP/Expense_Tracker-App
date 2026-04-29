import 'package:intl/intl.dart';

class Formatters {
  // Currency (Indian)
  static final NumberFormat _currency =
  NumberFormat.currency(locale: 'en_IN', symbol: '₹');

  static String currency(double amount) {
    return _currency.format(amount);
  }

  // Number with commas (no symbol)
  static final NumberFormat _number =
  NumberFormat('#,##,###', 'en_IN');

  static String number(double value) {
    return _number.format(value);
  }

  // Date: 03 Apr 2026
  static final DateFormat _date = DateFormat('dd MMM yyyy');

  static String date(DateTime date) {
    return _date.format(date);
  }

  // Month: April 2026
  static final DateFormat _month = DateFormat('MMMM yyyy');

  static String month(DateTime date) {
    return _month.format(date);
  }
}