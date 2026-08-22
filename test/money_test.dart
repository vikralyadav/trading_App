import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/money/money_format.dart';

void main() {
  group('Money arithmetic', () {
    test('addition is exact where doubles would drift', () {
      final Money sum = Money.fromRupees(0.1) + Money.fromRupees(0.2);
      expect(sum, Money.fromRupees(0.3));
      expect(sum.paise, 30);
      // The equivalent double arithmetic is famously not 0.3.
      expect(0.1 + 0.2 == 0.3, isFalse);
    });

    test('quantity multiplication stays exact over odd prices', () {
      final Money price = Money.fromRupees(1234.57);
      expect((price * 7).paise, 123457 * 7);
      expect(MoneyFormat.plain(price * 7), '8,641.99');
    });

    test('parse handles grouped input and rounds the third decimal', () {
      expect(Money.parse('1,234.5').paise, 123450);
      expect(Money.parse('99').paise, 9900);
      expect(Money.parse('1.005').paise, 101);
      expect(Money.parse('-12.34').paise, -1234);
      expect(() => Money.parse('1.2.3'), throwsFormatException);
    });

    test('scaled splits proportionally and rounds half away from zero', () {
      final Money invested = Money.fromRupees(1000);
      // Keeping 1 of 3 units of a 1000 rupee cost basis.
      expect(invested.scaled(1, 3).paise, 33333);
      expect(invested.scaled(2, 3).paise, 66667);
      expect(
        invested.scaled(1, 3).paise + invested.scaled(2, 3).paise,
        100000,
      );
    });

    test('percentOf is safe when the base is zero', () {
      expect(Money.fromRupees(10).percentOf(Money.zero), 0);
      expect(
        Money.fromRupees(50).percentOf(Money.fromRupees(1000)),
        closeTo(5, 0.0001),
      );
    });
  });

  group('MoneyFormat', () {
    test('groups digits the Indian way', () {
      expect(MoneyFormat.plain(Money.fromRupees(1234567.89)), '12,34,567.89');
      expect(MoneyFormat.plain(Money.fromRupees(999)), '999.00');
      expect(MoneyFormat.plain(Money.fromRupees(1000)), '1,000.00');
      expect(MoneyFormat.plain(Money.fromRupees(100000)), '1,00,000.00');
    });

    test('signs are explicit when asked for', () {
      expect(MoneyFormat.plain(Money.fromRupees(12.4), signed: true), '+12.40');
      expect(MoneyFormat.plain(Money.fromRupees(-12.4), signed: true), '-12.40');
      expect(MoneyFormat.percent(-1.2345), '-1.23%');
      expect(MoneyFormat.percent(0), '0.00%');
    });
  });
}
