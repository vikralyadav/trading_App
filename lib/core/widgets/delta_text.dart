import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../money/money.dart';
import '../money/money_format.dart';

/// `+12.40 (+0.42%)` in the movement colour. Used for both day change and P&L
/// so the two always read identically.
class DeltaText extends StatelessWidget {
  const DeltaText({
    super.key,
    required this.amount,
    required this.percent,
    this.style,
    this.showPercent = true,
    this.showAmount = true,
  });

  final Money amount;
  final double percent;
  final TextStyle? style;
  final bool showPercent;
  final bool showAmount;

  @override
  Widget build(BuildContext context) {
    final Color color = AppColors.forChange(!amount.isNegative);
    final String amountText = MoneyFormat.plain(amount, signed: true);
    final String percentText = MoneyFormat.percent(percent);
    final String text = showAmount && showPercent
        ? '$amountText ($percentText)'
        : showAmount
            ? amountText
            : percentText;

    return Text(
      text,
      style: (style ?? AppTextStyles.delta).copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
