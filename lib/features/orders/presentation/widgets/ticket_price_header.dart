import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money_format.dart';
import '../../../../core/widgets/delta_text.dart';
import '../../../../core/widgets/live_quote_builder.dart';
import '../../../../core/widgets/price_flash.dart';
import '../../../market/domain/entities/quote.dart';

/// Live LTP for the instrument being traded.
///
/// It subscribes directly to the symbol rather than reading the bloc, so price
/// movement never rebuilds the quantity field or steals focus from it.
class TicketPriceHeader extends StatelessWidget {
  const TicketPriceHeader({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(symbol, style: AppTextStyles.symbol.copyWith(fontSize: 16)),
                const SizedBox(height: 3),
                Text(
                  AppConstants.nameOf(symbol),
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
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      MoneyFormat.currency(quote.lastTradedPrice),
                      style: AppTextStyles.price.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 4),
                    DeltaText(
                      amount: quote.change,
                      percent: quote.changePercent,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
