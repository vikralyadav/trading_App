import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money_format.dart';
import '../../../../core/widgets/delta_text.dart';
import '../../../../core/widgets/live_quote_builder.dart';
import '../../../../core/widgets/price_flash.dart';
import '../../../market/domain/entities/quote.dart';

/// One watchlist row.
///
/// The row is keyed by symbol and holds no price of its own — the live numbers
/// live inside [LiveQuoteBuilder]. Reordering therefore moves a widget that has
/// no price state to carry, which is why a dragged row can never display
/// another stock's tick.
class WatchlistRow extends StatelessWidget {
  const WatchlistRow({
    super.key,
    required this.symbol,
    required this.index,
    required this.onTap,
    required this.onRemove,
  });

  final String symbol;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
          child: Row(
            children: <Widget>[
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 18),
                  child: Icon(
                    Icons.drag_indicator,
                    size: 18,
                    color: AppColors.textFaint,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(symbol, style: AppTextStyles.symbol),
                    const SizedBox(height: 2),
                    Text(
                      AppConstants.nameOf(symbol),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              LiveQuoteBuilder(
                symbol: symbol,
                builder: (BuildContext context, Quote quote) => PriceFlash(
                  value: quote.lastTradedPrice,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          MoneyFormat.plain(quote.lastTradedPrice),
                          style: AppTextStyles.price,
                        ),
                        const SizedBox(height: 3),
                        DeltaText(
                          amount: quote.change,
                          percent: quote.changePercent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove $symbol',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.textFaint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
