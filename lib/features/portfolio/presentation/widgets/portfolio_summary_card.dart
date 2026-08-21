import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_format.dart';
import '../../domain/entities/portfolio_valuation.dart';

/// Aggregate header.
///
/// It is computed from the same price snapshot and the same per-position
/// arithmetic as the rows below it, so the total on screen is always exactly
/// the sum of the rows on screen.
class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({
    super.key,
    required this.valuation,
    required this.cashBalance,
  });

  final PortfolioValuation valuation;
  final Money cashBalance;

  @override
  Widget build(BuildContext context) {
    final Color pnlColor = AppColors.forChange(!valuation.pnl.isNegative);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'TOTAL P&L',
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textFaint, letterSpacing: 1),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                MoneyFormat.currency(valuation.pnl, signed: true),
                style: AppTextStyles.priceLarge.copyWith(color: pnlColor),
              ),
              const SizedBox(width: 10),
              Text(
                MoneyFormat.percent(valuation.pnlPercent),
                style: AppTextStyles.delta
                    .copyWith(color: pnlColor, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              _Cell(
                label: 'Invested',
                value: MoneyFormat.currency(valuation.invested),
              ),
              _Cell(
                label: 'Current',
                value: MoneyFormat.currency(valuation.current),
              ),
              _Cell(
                label: 'Cash',
                value: MoneyFormat.currency(cashBalance),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: AppColors.textFaint),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.mono.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
