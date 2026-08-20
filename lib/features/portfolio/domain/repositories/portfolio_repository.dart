import '../../../../core/money/money.dart';
import '../entities/portfolio.dart';

/// Cash + holdings, read synchronously and observed reactively.
///
/// [current] exists so an order can be validated against the true balance in
/// the same synchronous turn in which it is priced — there is no await between
/// "check the balance" and "spend the balance", so two rapid submits cannot
/// both pass the same margin check.
abstract class PortfolioRepository {
  Portfolio get current;

  Stream<Portfolio> get changes;

  Future<Portfolio> load();

  Future<Portfolio> applyBuy(String symbol, int quantity, Money price);

  Future<Portfolio> applySell(String symbol, int quantity, Money price);

  Future<Portfolio> reset();

  Future<void> dispose();
}
