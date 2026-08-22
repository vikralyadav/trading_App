import '../../../../core/money/money.dart';
import '../entities/portfolio.dart';


abstract class PortfolioRepository {
  Portfolio get current;

  Stream<Portfolio> get changes;

  Future<Portfolio> load();

  Future<Portfolio> applyBuy(String symbol, int quantity, Money price);

  Future<Portfolio> applySell(String symbol, int quantity, Money price);

  Future<Portfolio> reset();

  Future<void> dispose();
}
