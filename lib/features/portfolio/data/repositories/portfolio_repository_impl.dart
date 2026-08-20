import 'dart:async';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/portfolio.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../datasources/portfolio_local_data_source.dart';
import '../models/portfolio_model.dart';

/// Offline-first: the in-memory [Portfolio] is the working copy the UI reads,
/// and every mutation writes through to disk before the future completes, so a
/// confirmed order is a durable order.
class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl(this._local);

  final PortfolioLocalDataSource _local;
  final StreamController<Portfolio> _controller =
      StreamController<Portfolio>.broadcast();

  static const Portfolio _empty = Portfolio(
    cashBalance: AppConstants.openingBalance,
    holdings: <Holding>[],
  );

  Portfolio _portfolio = _empty;

  @override
  Portfolio get current => _portfolio;

  @override
  Stream<Portfolio> get changes => _controller.stream;

  @override
  Future<Portfolio> load() async {
    final PortfolioModel? stored = await _local.read();
    _portfolio = stored?.toEntity() ?? _empty;
    _emit();
    return _portfolio;
  }

  @override
  Future<Portfolio> applyBuy(String symbol, int quantity, Money price) {
    return _commit(_portfolio.withBuy(symbol, quantity, price));
  }

  @override
  Future<Portfolio> applySell(String symbol, int quantity, Money price) {
    return _commit(_portfolio.withSell(symbol, quantity, price));
  }

  @override
  Future<Portfolio> reset() {
    return _commit(_empty);
  }

  Future<Portfolio> _commit(Portfolio next) async {
    _portfolio = next;
    await _local.write(PortfolioModel.fromEntity(next));
    _emit();
    return next;
  }

  void _emit() {
    if (!_controller.isClosed) _controller.add(_portfolio);
  }

  @override
  Future<void> dispose() => _controller.close();
}
