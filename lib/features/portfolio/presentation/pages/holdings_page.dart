import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/portfolio_valuation.dart';
import '../bloc/holdings_bloc.dart';
import '../widgets/holding_row.dart';
import '../widgets/portfolio_summary_card.dart';

class HoldingsPage extends StatelessWidget {
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Holdings'),
        actions: const <Widget>[_SortMenu()],
      ),
      body: BlocBuilder<HoldingsBloc, HoldingsState>(
        // The list itself is rebuilt only when the ranking or the positions
        // change — not on every tick. Per-row numbers come from each row's own
        // stream subscription.
        buildWhen: (HoldingsState previous, HoldingsState current) =>
            previous.holdings != current.holdings ||
            previous.status != current.status,
        builder: (BuildContext context, HoldingsState state) {
          if (state.isEmpty) {
            return const EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No holdings yet',
              message:
                  'Buy a stock from the market or a watchlist and it will show '
                  'up here with live P&L.',
            );
          }

          return Column(
            children: <Widget>[
              const _SummaryHeader(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: state.holdings.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Holding holding = state.holdings[index];
                    return HoldingRow(
                      key: ValueKey<String>(holding.symbol),
                      holding: holding,
                      onTap: () => Navigator.of(context).push(
                        AppRouter.ticket(symbol: holding.symbol),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Isolated so a change in the aggregate repaints the card and nothing else.
class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsBloc, HoldingsState, _SummaryData>(
      selector: (HoldingsState state) => _SummaryData(
        valuation: state.valuation,
        cashBalance: state.cashBalance,
      ),
      builder: (BuildContext context, _SummaryData data) =>
          PortfolioSummaryCard(
        valuation: data.valuation,
        cashBalance: data.cashBalance,
      ),
    );
  }
}

class _SummaryData {
  const _SummaryData({required this.valuation, required this.cashBalance});

  final PortfolioValuation valuation;
  final Money cashBalance;

  @override
  bool operator ==(Object other) =>
      other is _SummaryData &&
      other.valuation == valuation &&
      other.cashBalance == cashBalance;

  @override
  int get hashCode => Object.hash(valuation, cashBalance);
}

class _SortMenu extends StatelessWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsBloc, HoldingsState, HoldingsSort>(
      selector: (HoldingsState state) => state.sort,
      builder: (BuildContext context, HoldingsSort sort) {
        return PopupMenuButton<HoldingsSort>(
          tooltip: 'Sort holdings',
          initialValue: sort,
          onSelected: (HoldingsSort value) =>
              context.read<HoldingsBloc>().add(HoldingsSortChanged(value)),
          itemBuilder: (BuildContext context) =>
              <PopupMenuEntry<HoldingsSort>>[
            for (final HoldingsSort option in HoldingsSort.values)
              PopupMenuItem<HoldingsSort>(
                value: option,
                child: Text(option.label),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.swap_vert, size: 18),
                const SizedBox(width: 4),
                Text(
                  sort.label.split(':').first,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
