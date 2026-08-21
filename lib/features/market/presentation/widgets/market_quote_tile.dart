import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money_format.dart';
import '../../../../core/widgets/delta_text.dart';
import '../../../../core/widgets/live_quote_builder.dart';
import '../../../../core/widgets/price_flash.dart';
import '../../domain/entities/quote.dart';

/// One instrument on the market overview.
///
/// Everything outside [LiveQuoteBuilder] — the symbol, the company name, the
/// tap target — is built once. Only the price block is rebuilt on a tick.
class MarketQuoteTile extends StatelessWidget {
  const MarketQuoteTile({
    super.key,
    required this.symbol,
    required this.onTap,
  });

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(symbol, style: AppTextStyles.symbol),
                    const SizedBox(height: 3),
                    Text(
                      AppConstants.nameOf(symbol),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              LiveQuoteBuilder(
                symbol: symbol,
                builder: (BuildContext context, Quote quote) => PriceFlash(
                  value: quote.lastTradedPrice,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.textFaint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
