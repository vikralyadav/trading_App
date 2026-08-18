import 'money.dart';

/// Formatting helpers for dense numeric UI.
///
/// Uses the Indian digit grouping convention (last three digits, then pairs)
/// which is what a user of an Indian broking app expects: 12,34,567.89.
class MoneyFormat {
  const MoneyFormat._();

  static const String rupee = '\u20B9';

  /// `12,34,567.89`
  static String plain(Money amount, {bool signed = false}) {
    final int paise = amount.paise.abs();
    final String rupees = _group((paise ~/ 100).toString());
    final String fraction = (paise % 100).toString().padLeft(2, '0');
    return '${_sign(amount, signed)}$rupees.$fraction';
  }

  /// `₹12,34,567.89`
  static String currency(Money amount, {bool signed = false}) {
    return '${_sign(amount, signed)}$rupee${plain(amount.abs())}';
  }

  /// `+1.24%`
  static String percent(double value, {bool signed = true, int decimals = 2}) {
    final String sign = value < 0
        ? '-'
        : signed && value > 0
            ? '+'
            : '';
    return '$sign${value.abs().toStringAsFixed(decimals)}%';
  }

  /// `1,20,000`
  static String quantity(int value) {
    final String grouped = _group(value.abs().toString());
    return value < 0 ? '-$grouped' : grouped;
  }

  /// `₹1.24L` / `₹3.10Cr` for summary tiles where horizontal space is tight.
  static String compact(Money amount) {
    final int rupees = amount.paise.abs() ~/ 100;
    final String sign = amount.isNegative ? '-' : '';
    if (rupees >= 10000000) {
      return '$sign$rupee${(rupees / 10000000).toStringAsFixed(2)}Cr';
    }
    if (rupees >= 100000) {
      return '$sign$rupee${(rupees / 100000).toStringAsFixed(2)}L';
    }
    return currency(amount);
  }

  static String _sign(Money amount, bool signed) {
    if (amount.isNegative) return '-';
    if (signed && amount.isPositive) return '+';
    return '';
  }

  static String _group(String digits) {
    if (digits.length <= 3) return digits;
    final String last3 = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);
    final List<String> parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    parts.add(last3);
    return parts.join(',');
  }
}
