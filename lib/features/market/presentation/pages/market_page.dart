import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/section_header.dart';
import '../cubit/feed_settings_cubit.dart';
import '../widgets/market_quote_tile.dart';

/// Live prices for the 10 instruments.
///
/// A fixed [itemExtent] lets the viewport skip layout for off-screen rows,
/// which matters once the feed is pushed to stress rates.
class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: <Widget>[
          const _FeedRateBadge(),
          IconButton(
            tooltip: 'Feed settings',
            onPressed: () =>
                Navigator.of(context).push(AppRouter.feedSettings()),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          const SectionHeader(
            children: <Widget>[
              Expanded(child: Text('SYMBOL')),
              Text('LTP / CHANGE'),
              SizedBox(width: 22),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemExtent: 72,
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: AppConstants.symbols.length,
              itemBuilder: (BuildContext context, int index) {
                final String symbol = AppConstants.symbols[index];
                return MarketQuoteTile(
                  key: ValueKey<String>(symbol),
                  symbol: symbol,
                  onTap: () => Navigator.of(context)
                      .push(AppRouter.ticket(symbol: symbol)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Small always-visible reminder of how hard the feed is being driven.
class _FeedRateBadge extends StatelessWidget {
  const _FeedRateBadge();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedSettingsCubit, FeedSettingsState>(
      builder: (BuildContext context, FeedSettingsState state) {
        final Color color = state.isRunning ? AppColors.up : AppColors.accent;
        return Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withAlpha(28),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withAlpha(90)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  height: 6,
                  width: 6,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  state.isRunning ? '${state.aggregateRate}/s' : 'Paused',
                  style: AppTextStyles.caption.copyWith(color: color),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
