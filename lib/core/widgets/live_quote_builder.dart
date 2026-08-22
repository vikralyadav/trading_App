import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/market/domain/entities/quote.dart';
import '../../features/market/domain/repositories/market_repository.dart';


class LiveQuoteBuilder extends StatelessWidget {
  const LiveQuoteBuilder({
    super.key,
    required this.symbol,
    required this.builder,
    this.placeholder,
  });

  final String symbol;
  final Widget Function(BuildContext context, Quote quote) builder;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final MarketRepository market = context.read<MarketRepository>();
    return StreamBuilder<Quote>(
      stream: market.watchQuote(symbol),
      initialData: market.quoteOf(symbol),
      builder: (BuildContext context, AsyncSnapshot<Quote> snapshot) {
        final Quote? quote = snapshot.data;
        if (quote == null) {
          return placeholder ?? const SizedBox.shrink();
        }
        return builder(context, quote);
      },
    );
  }
}
