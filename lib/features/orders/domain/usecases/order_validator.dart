import '../../../../core/error/failure.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_format.dart';
import '../entities/order_side.dart';

/// The single definition of "is this order allowed?".
///
/// The ticket bloc calls it on every keystroke and on every price tick to drive
/// inline errors; [PlaceOrder] calls it again at submission against the
/// authoritative balance and LTP. Because both paths share this class, the
/// button and the executor can never disagree.
class OrderValidator {
  const OrderValidator();

  /// Parses raw text into a share count. Fractional, negative, zero and junk
  /// input all fail here, so they can never reach the executor.
  ParsedQuantity parseQuantity(String raw) {
    final String text = raw.trim();
    if (text.isEmpty) {
      return const ParsedQuantity.invalid('Enter a quantity.');
    }
    if (text.contains('.') || text.contains(',')) {
      return const ParsedQuantity.invalid(
        'Quantity must be a whole number of shares.',
      );
    }
    final int? parsed = int.tryParse(text);
    if (parsed == null) {
      return const ParsedQuantity.invalid('Quantity must be a number.');
    }
    if (parsed <= 0) {
      return const ParsedQuantity.invalid('Quantity must be at least 1.');
    }
    if (parsed > maxQuantity) {
      return const ParsedQuantity.invalid(
        'Quantity is above the $maxQuantity share limit.',
      );
    }
    return ParsedQuantity.valid(parsed);
  }

  /// Checks an already-parsed quantity against cash and holdings.
  ValidationFailure? check({
    required OrderSide side,
    required String symbol,
    required int quantity,
    required Money lastTradedPrice,
    required Money availableCash,
    required int quantityHeld,
  }) {
    if (quantity <= 0) {
      return const ValidationFailure('Quantity must be at least 1.');
    }
    if (side.isBuy) {
      final Money orderValue = lastTradedPrice * quantity;
      if (orderValue > availableCash) {
        return ValidationFailure(
          'Order value ${MoneyFormat.currency(orderValue)} is more than your '
          'available balance of ${MoneyFormat.currency(availableCash)}.',
        );
      }
      return null;
    }
    if (quantityHeld == 0) {
      return ValidationFailure('You do not hold any $symbol to sell.');
    }
    if (quantity > quantityHeld) {
      return ValidationFailure(
        'You hold ${MoneyFormat.quantity(quantityHeld)} $symbol. '
        'Reduce the quantity to sell.',
      );
    }
    return null;
  }

  static const int maxQuantity = 1000000;
}

/// Result of parsing the quantity field.
class ParsedQuantity {
  const ParsedQuantity.valid(this.value) : error = null;

  const ParsedQuantity.invalid(this.error) : value = null;

  final int? value;
  final String? error;

  bool get isValid => value != null;
}
