import '../../../../core/storage/key_value_store.dart';
import '../models/portfolio_model.dart';

abstract class PortfolioLocalDataSource {
  Future<PortfolioModel?> read();

  Future<void> write(PortfolioModel portfolio);

  Future<void> clear();
}

class PortfolioLocalDataSourceImpl implements PortfolioLocalDataSource {
  PortfolioLocalDataSourceImpl(this._store);

  final KeyValueStore _store;

  @override
  Future<PortfolioModel?> read() async {
    final Map<String, dynamic>? json =
        await _store.readJson(StorageKeys.portfolio);
    if (json == null) return null;
    try {
      return PortfolioModel.fromJson(json);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(PortfolioModel portfolio) =>
      _store.writeJson(StorageKeys.portfolio, portfolio.toJson());

  @override
  Future<void> clear() => _store.remove(StorageKeys.portfolio);
}
