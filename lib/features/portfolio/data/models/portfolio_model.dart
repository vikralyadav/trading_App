import '../../../../core/money/money.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/portfolio.dart';

class HoldingModel {
  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.investedPaise,
  });

  factory HoldingModel.fromEntity(Holding holding) => HoldingModel(
        symbol: holding.symbol,
        quantity: holding.quantity,
        investedPaise: holding.investedValue.paise,
      );

  factory HoldingModel.fromJson(Map<String, dynamic> json) => HoldingModel(
        symbol: json['symbol'] as String,
        quantity: json['qty'] as int,
        investedPaise: json['invested'] as int,
      );

  final String symbol;
  final int quantity;
  final int investedPaise;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'symbol': symbol,
        'qty': quantity,
        'invested': investedPaise,
      };

  Holding toEntity() => Holding(
        symbol: symbol,
        quantity: quantity,
        investedValue: Money(investedPaise),
      );
}

class PortfolioModel {
  const PortfolioModel({required this.cashPaise, required this.holdings});

  factory PortfolioModel.fromEntity(Portfolio portfolio) => PortfolioModel(
        cashPaise: portfolio.cashBalance.paise,
        holdings: portfolio.holdings
            .map(HoldingModel.fromEntity)
            .toList(growable: false),
      );

  factory PortfolioModel.fromJson(Map<String, dynamic> json) => PortfolioModel(
        cashPaise: json['cash'] as int,
        holdings: (json['holdings'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(HoldingModel.fromJson)
            .toList(growable: false),
      );

  final int cashPaise;
  final List<HoldingModel> holdings;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'cash': cashPaise,
        'holdings': holdings.map((HoldingModel h) => h.toJson()).toList(),
      };

  Portfolio toEntity() => Portfolio(
        cashBalance: Money(cashPaise),
        holdings: holdings
            .map((HoldingModel h) => h.toEntity())
            .where((Holding h) => !h.isEmpty)
            .toList(growable: false),
      );
}
