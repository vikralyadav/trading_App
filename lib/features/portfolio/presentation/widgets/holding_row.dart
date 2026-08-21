import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_format.dart';
import '../../../../core/widgets/delta_text.dart';
import '../../../../core/widgets/live_quote_builder.dart';
import '../../../../core/widgets/price_flash.dart';
import '../../../market/domain/entities/quote.dart';
import '../../domain/entities/holding.dart';

/// One open position.
///
/// Quantity and average cost come from the bloc (they only change when an order
/// fills). LTP, current value and P&L come from this row's own subscription, so
/// a tick repaints one row instead of the list.
class HoldingRow extends StatelessWidget {
  const HoldingRow({super.key, required this.holding, required this.onTap});

  final Holding holding;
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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(holding.symbol, style: AppTextStyles.symbol),
                        const SizedBox(height: 3),
                        Text(
                          '${MoneyFormat.quantity(holding.quantity)} qty  ·  '
                          'avg ${MoneyFormat.plain(holding.averagePrice)}',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  LiveQuoteBuilder(
                    symbol: holding.symbol,
                    builder: (BuildContext context, Quote quote) {
                      final Money value =
                          holding.currentValue(quote.lastTradedPrice);
                      final Money pnl =
                          holding.unrealisedPnl(quote.lastTradedPrice);
                      return PriceFlash(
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
                                MoneyFormat.currency(value),
                                style: AppTextStyles.price,
                              ),
                              const SizedBox(height: 3),
                              DeltaText(
                                amount: pnl,
                                percent: holding
                                    .pnlPercent(quote.lastTradedPrice),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  _Metric(
                    label: 'Invested',
                    value: MoneyFormat.currency(holding.investedValue),
                  ),
                  LiveQuoteBuilder(
                    symbol: holding.symbol,
                    builder: (BuildContext context, Quote quote) => _Metric(
                      label: 'LTP',
                      value: MoneyFormat.plain(quote.lastTradedPrice),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Row(
        children: <Widget>[
          Text(
            '$label ',
            style: AppTextStyles.caption.copyWith(color: AppColors.textFaint),
          ),
          Text(
            value,
            style: AppTextStyles.mono.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
