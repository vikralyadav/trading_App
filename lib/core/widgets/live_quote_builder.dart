import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/market/domain/entities/quote.dart';
import '../../features/market/domain/repositories/market_repository.dart';

/// Subscribes to exactly one symbol and rebuilds only its own subtree.
///
/// This is the mechanism behind "only the affected cells visibly change": a
/// price row is a const-ish widget whose live numbers sit behind one of these,
/// so a tick on RELIANCE never marks the INFY row dirty. `initialData` comes
/// from the synchronous snapshot so a row that scrolls into view paints the
/// current price on its first frame instead of flashing a placeholder.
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
