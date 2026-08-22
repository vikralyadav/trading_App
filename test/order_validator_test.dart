import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/orders/domain/entities/order_side.dart';
import 'package:trading_app/features/orders/domain/usecases/order_validator.dart';

void main() {
  const OrderValidator validator = OrderValidator();

  group('quantity parsing', () {
    test('accepts whole positive numbers', () {
      expect(validator.parseQuantity('7').value, 7);
      expect(validator.parseQuantity('  12 ').value, 12);
    });

    test('rejects fractional, zero, negative and junk input', () {
      for (final String input in <String>['1.5', '0', '-3', 'ten', '', '1,5']) {
        final ParsedQuantity parsed = validator.parseQuantity(input);
        expect(parsed.isValid, isFalse, reason: 'input "$input"');
        expect(parsed.error, isNotNull);
      }
    });
  });

  group('affordability', () {
    test('blocks a buy that exceeds the balance', () {
      final String? error = validator
          .check(
            side: OrderSide.buy,
            symbol: 'TCS',
            quantity: 4,
            lastTradedPrice: Money.fromRupees(1000),
            availableCash: Money.fromRupees(3999.99),
            quantityHeld: 0,
          )
          ?.message;
      expect(error, isNotNull);
    });

    test('allows a buy for exactly the balance', () {
      expect(
        validator.check(
          side: OrderSide.buy,
          symbol: 'TCS',
          quantity: 4,
          lastTradedPrice: Money.fromRupees(1000),
          availableCash: Money.fromRupees(4000),
          quantityHeld: 0,
        ),
        isNull,
      );
    });

    test('blocks a sell beyond the held quantity', () {
      expect(
        validator.check(
          side: OrderSide.sell,
          symbol: 'TCS',
          quantity: 3,
          lastTradedPrice: Money.fromRupees(1000),
          availableCash: Money.zero,
          quantityHeld: 2,
        ),
        isNotNull,
      );
    });
  });
}
