import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'fr_FR', symbol: 'XOF', decimalDigits: 2);

  static final NumberFormat _compactCurrency =
      NumberFormat.compactCurrency(locale: 'fr_FR', symbol: 'XOF');

  static final NumberFormat _number =
      NumberFormat.decimalPattern('fr_FR');

  static final NumberFormat _compactNumber =
      NumberFormat.compact(locale: 'fr_FR');

  static final DateFormat _shortDate = DateFormat.yMMMd('fr_FR');
  static final DateFormat _monthYear = DateFormat.yMMMM('fr_FR');

  static String monthYear(DateTime d) => _monthYear.format(d);
  static final DateFormat _dayMonth = DateFormat('dd MMM', 'fr_FR');

  static String currency(num value) => _currency.format(value);
  static String compactCurrency(num value) => _compactCurrency.format(value);
  static String number(num value) => _number.format(value);
  static String compactNumber(num value) => _compactNumber.format(value);

  static String percent(num value, {int fractionDigits = 1}) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(fractionDigits)} %';
  }

  static String shortDate(DateTime d) => _shortDate.format(d);
  static String dayMonth(DateTime d) => _dayMonth.format(d);
}
