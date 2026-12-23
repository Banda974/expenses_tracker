/// Number, money and date formatting without pulling in `intl`.
library;

/// Currency label used across the app. Change it here to switch currency.
const String kCurrencyCode = 'EGP';

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Formats [value] with a thousands separator and [decimals] decimal places.
String formatAmount(double value, {int decimals = 2}) {
  final bool negative = value < 0;
  final String fixed = value.abs().toStringAsFixed(decimals);
  final List<String> segments = fixed.split('.');
  final String whole = segments.first;
  final StringBuffer grouped = StringBuffer();
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      grouped.write(',');
    }
    grouped.write(whole[i]);
  }
  final String withDecimals =
      segments.length > 1 ? '$grouped.${segments[1]}' : '$grouped';
  return negative ? '-$withDecimals' : withDecimals;
}

/// Formats [value] as an amount plus the app currency, e.g. `1,250.00 EGP`.
String formatMoney(double value) => '${formatAmount(value)} $kCurrencyCode';

/// `December 2026`.
String formatMonthYear(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.year}';

/// `23 Dec 2026`.
String formatShortDate(DateTime date) =>
    '${date.day} ${_monthNames[date.month - 1].substring(0, 3)} ${date.year}';

/// `2026-12-23`, the format used in the CSV export.
String formatIsoDate(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
