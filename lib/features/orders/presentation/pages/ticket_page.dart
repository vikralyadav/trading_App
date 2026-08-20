import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_format.dart';
import '../../domain/entities/order_side.dart';
import '../bloc/ticket_bloc.dart';
import '../widgets/quantity_field.dart';
import '../widgets/side_selector.dart';
import '../widgets/ticket_price_header.dart';

/// Buy/Sell ticket for a single instrument.
///
/// The page is deliberately split into small selector-driven widgets: the price
/// header owns the live LTP, the value strip owns quantity x LTP, and the
/// button owns validity. A tick therefore repaints two small rows, never the
/// whole form.
class TicketPage extends StatelessWidget {
  const TicketPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String symbol = context.read<TicketBloc>().state.symbol;

    return BlocListener<TicketBloc, TicketState>(
      listenWhen: (TicketState previous, TicketState current) =>
          previous.status != current.status,
      listener: (BuildContext context, TicketState state) {
        if (state.status == TicketStatus.success &&
            state.placedOrder != null) {
          Navigator.of(context)
              .pushReplacement(AppRouter.confirmation(state.placedOrder!));
        }
        if (state.status == TicketStatus.failure && state.submitError != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.submitError!)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(symbol),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(18),
            child: Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppConstants.nameOf(symbol),
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              TicketPriceHeader(symbol: symbol),
              const SizedBox(height: 20),
              const _SideRow(),
              const SizedBox(height: 22),
              const _QuantityRow(),
              const SizedBox(height: 18),
              const _OrderValueStrip(),
              const SizedBox(height: 22),
              const _SubmitButton(),
              const SizedBox(height: 12),
              const _Disclaimer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TicketBloc, TicketState, OrderSide>(
      selector: (TicketState state) => state.side,
      builder: (BuildContext context, OrderSide side) => SideSelector(
        side: side,
        onChanged: (OrderSide value) =>
            context.read<TicketBloc>().add(TicketSideChanged(value)),
      ),
    );
  }
}

class _QuantityRow extends StatelessWidget {
  const _QuantityRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketBloc, TicketState>(
      buildWhen: (TicketState previous, TicketState current) =>
          previous.validationError != current.validationError ||
          previous.side != current.side ||
          previous.quantityHeld != current.quantityHeld ||
          previous.availableCash != current.availableCash,
      builder: (BuildContext context, TicketState state) {
        return QuantityField(
          errorText: state.validationError,
          helperText: _helper(state),
          onChanged: (String value) =>
              context.read<TicketBloc>().add(TicketQuantityChanged(value)),
        );
      },
    );
  }

  String _helper(TicketState state) {
    if (state.side.isBuy) {
      final Money price = state.lastTradedPrice;
      final int affordable =
          price.isZero ? 0 : state.availableCash.paise ~/ price.paise;
      return 'Balance ${MoneyFormat.currency(state.availableCash)}  ·  '
          'up to ${MoneyFormat.quantity(affordable)} shares at the current LTP';
    }
    return 'You hold ${MoneyFormat.quantity(state.quantityHeld)} '
        '${state.symbol}';
  }
}

/// Projected order value. Recomputed on every tick *and* on every keystroke,
/// because it depends on both.
class _OrderValueStrip extends StatelessWidget {
  const _OrderValueStrip();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketBloc, TicketState>(
      buildWhen: (TicketState previous, TicketState current) =>
          previous.quantity != current.quantity ||
          previous.lastTradedPrice != current.lastTradedPrice ||
          previous.side != current.side,
      builder: (BuildContext context, TicketState state) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: <Widget>[
              _Line(
                label: 'Price at submission (LTP)',
                value: MoneyFormat.currency(state.lastTradedPrice),
              ),
              const SizedBox(height: 8),
              _Line(
                label: 'Quantity',
                value: state.quantity == null
                    ? '—'
                    : MoneyFormat.quantity(state.quantity!),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1),
              ),
              _Line(
                label: 'Order value',
                value: MoneyFormat.currency(state.orderValue),
                emphasised: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: emphasised ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: emphasised ? 13 : 12.5,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.mono.copyWith(
            fontSize: emphasised ? 16 : 13,
            fontWeight: emphasised ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketBloc, TicketState>(
      buildWhen: (TicketState previous, TicketState current) =>
          previous.canSubmit != current.canSubmit ||
          previous.side != current.side ||
          previous.status != current.status,
      builder: (BuildContext context, TicketState state) {
        final Color color =
            state.side.isBuy ? AppColors.up : AppColors.down;
        return FilledButton(
          onPressed: state.canSubmit
              ? () => context.read<TicketBloc>().add(const TicketSubmitted())
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: AppColors.background,
            disabledBackgroundColor: AppColors.surfaceRaised,
            disabledForegroundColor: AppColors.textFaint,
          ),
          child: state.isSubmitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('${state.side.label} ${state.symbol}'),
        );
      },
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Market order. It fills at the last traded price at the moment you '
      'submit, which may differ from the price shown by one tick.',
      textAlign: TextAlign.center,
      style: AppTextStyles.caption
          .copyWith(color: AppColors.textFaint, height: 1.4),
    );
  }
}
