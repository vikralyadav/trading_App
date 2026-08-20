import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/money/money_format.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/order_side.dart';
import '../../domain/entities/trade_order.dart';
import '../bloc/order_history_cubit.dart';

/// The order book: every fill, newest first.
class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key, this.embedded = false});

  /// True when shown as a bottom-navigation tab (no back button).
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        automaticallyImplyLeading: !embedded,
      ),
      body: BlocBuilder<OrderHistoryCubit, OrderHistoryState>(
        builder: (BuildContext context, OrderHistoryState state) {
          if (state.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message:
                  'Every buy and sell you place is recorded here, and stays '
                  'here after you restart the app.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: state.orders.length,
            itemBuilder: (BuildContext context, int index) {
              final TradeOrder order = state.orders[index];
              return _OrderTile(order: order);
            },
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final Color sideColor = order.side.isBuy ? AppColors.up : AppColors.down;

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context)
            .push(AppRouter.ticket(symbol: order.symbol, side: order.side)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: sideColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.side.label,
                  style: AppTextStyles.caption.copyWith(
                    color: sideColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(order.symbol, style: AppTextStyles.symbol),
                    const SizedBox(height: 3),
                    Text(
                      '${MoneyFormat.quantity(order.quantity)} @ '
                      '${MoneyFormat.plain(order.executedPrice)}  ·  '
                      '${_time(order.placedAt)}',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    MoneyFormat.currency(order.orderValue),
                    style: AppTextStyles.mono.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (order.realisedPnl != null) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      '${MoneyFormat.currency(order.realisedPnl!, signed: true)} booked',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.forChange(
                          !order.realisedPnl!.isNegative,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _time(DateTime at) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(at.day)}/${two(at.month)} ${two(at.hour)}:${two(at.minute)}';
  }
}
