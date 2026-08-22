import 'package:equatable/equatable.dart';

///].
class Money extends Equatable implements Comparable<Money> {
  const Money(this.paise);

  factory Money.fromRupees(num rupees) => Money((rupees * 100).round());


  factory Money.parse(String input) {
    final String text = input.trim().replaceAll(',', '').replaceAll('\u20B9', '');
    if (text.isEmpty) throw const FormatException('Amount is empty');

    final bool negative = text.startsWith('-');
    final String body = negative ? text.substring(1) : text;
    final List<String> parts = body.split('.');
    if (parts.length > 2) throw const FormatException('Amount has two decimal points');

    final int rupees = parts[0].isEmpty ? 0 : int.parse(parts[0]);
    int paise = 0;
    if (parts.length == 2 && parts[1].isNotEmpty) {
      final String fraction = parts[1].padRight(3, '0');
      paise = int.parse(fraction.substring(0, 2));
      // Round the third decimal half-up so 1.005 -> 1.01.
      if (int.parse(fraction[2]) >= 5) paise += 1;
    }
    final int total = rupees * 100 + paise;
    return Money(negative ? -total : total);
  }

  final int paise;

  static const Money zero = Money(0);

  bool get isZero => paise == 0;
  bool get isNegative => paise < 0;
  bool get isPositive => paise > 0;

  /// Only for chart axes / percentages. Never use this for balances.
  double get asDouble => paise / 100;

  Money operator +(Money other) => Money(paise + other.paise);

  Money operator -(Money other) => Money(paise - other.paise);

  Money operator -() => Money(-paise);

  /// Price x quantity. Quantity is always a whole number of shares, so the
  /// result stays exact.
  Money operator *(int quantity) => Money(paise * quantity);

  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  Money abs() => Money(paise.abs());

  /// Splits the amount proportionally, e.g. keeping the invested cost of the
  /// shares that remain after a partial sell. Rounds half away from zero.
  Money scaled(int numerator, int denominator) {
    if (denominator == 0) return Money.zero;
    return Money((paise * numerator / denominator).round());
  }

  /// Average cost per unit. Rounds to the nearest paisa.
  Money dividedBy(int divisor) {
    if (divisor == 0) return Money.zero;
    return Money((paise / divisor).round());
  }

  /// This amount expressed as a percentage of [base]. Returns 0 for a zero base
  /// so a fresh holding never renders `NaN` or `Infinity`.
  double percentOf(Money base) {
    if (base.paise == 0) return 0;
    return (paise * 100) / base.paise;
  }

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  List<Object?> get props => <Object?>[paise];

  @override
  String toString() => 'Money(${paise / 100})';
}
