import '../../../../core/money/money.dart';
import '../../domain/entities/quote.dart';

/// Serialisation boundary for [Quote]. Entities stay free of JSON concerns.
class QuoteModel {
  const QuoteModel({
    required this.symbol,
    required this.lastTradedPaise,
    required this.previousClosePaise,
    required this.updatedAtMillis,
  });

  factory QuoteModel.fromEntity(Quote quote) => QuoteModel(
        symbol: quote.symbol,
        lastTradedPaise: quote.lastTradedPrice.paise,
        previousClosePaise: quote.previousClose.paise,
        updatedAtMillis: quote.updatedAt.millisecondsSinceEpoch,
      );

  factory QuoteModel.fromJson(Map<String, dynamic> json) => QuoteModel(
        symbol: json['symbol'] as String,
        lastTradedPaise: json['ltp'] as int,
        previousClosePaise: json['prevClose'] as int,
        updatedAtMillis: json['updatedAt'] as int? ?? 0,
      );

  final String symbol;
  final int lastTradedPaise;
  final int previousClosePaise;
  final int updatedAtMillis;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'symbol': symbol,
        'ltp': lastTradedPaise,
        'prevClose': previousClosePaise,
        'updatedAt': updatedAtMillis,
      };

  Quote toEntity() => Quote(
        symbol: symbol,
        lastTradedPrice: Money(lastTradedPaise),
        previousClose: Money(previousClosePaise),
        direction: TickDirection.flat,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMillis),
      );
}
