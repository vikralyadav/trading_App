import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money_format.dart';
import '../../domain/entities/order_side.dart';
import '../../domain/entities/trade_order.dart';

/// Post-trade confirmation. Every number here comes from the stored order, not
/// from the live feed, so it still reads true minutes later.
class OrderConfirmationPage extends StatelessWidget {
  const OrderConfirmationPage({super.key, required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final Color sideColor =
        order.side.isBuy ? AppColors.up : AppColors.down;

    return Scaffold(
      appBar: AppBar(title: const Text('Order placed')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: <Widget>[
                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: sideColor.withAlpha(34),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check, color: sideColor, size: 26),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${order.side.label} ${MoneyFormat.quantity(order.quantity)} '
                      '${order.symbol}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppConstants.nameOf(order.symbol),
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    _Row(
                      label: 'Executed price',
                      value: MoneyFormat.currency(order.executedPrice),
                    ),
                    _Row(
                      label: 'Order value',
                      value: MoneyFormat.currency(order.orderValue),
                    ),
                    if (order.realisedPnl != null)
                      _Row(
                        label: 'Realised P&L',
                        value: MoneyFormat.currency(
                          order.realisedPnl!,
                          signed: true,
                        ),
                        valueColor: AppColors.forChange(
                          !order.realisedPnl!.isNegative,
                        ),
                      ),
                    _Row(label: 'Order ID', value: order.id),
                    _Row(label: 'Placed at', value: _timestamp(order.placedAt)),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timestamp(DateTime at) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(at.day)}/${two(at.month)}/${at.year}  '
        '${two(at.hour)}:${two(at.minute)}:${two(at.second)}';
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: AppTextStyles.mono.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
