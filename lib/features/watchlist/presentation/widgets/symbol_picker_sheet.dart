import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money_format.dart';
import '../../../../core/widgets/live_quote_builder.dart';
import '../../../market/domain/entities/quote.dart';
import '../../domain/entities/watchlist.dart';
import '../bloc/watchlist_bloc.dart';

/// Picker over the 10 tradable instruments.
///
/// It reads the watchlist straight from the bloc, so the tick marks update as
/// the user adds and removes without the sheet closing, and symbols keep their
/// fixed order instead of jumping around under a finger mid-selection.
class SymbolPickerSheet extends StatelessWidget {
  const SymbolPickerSheet({super.key, required this.watchlistId});

  final String watchlistId;

  static Future<void> show(BuildContext context, String watchlistId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) =>
          SymbolPickerSheet(watchlistId: watchlistId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (BuildContext context, WatchlistState state) {
        final Watchlist? watchlist = state.collection.byId(watchlistId);
        if (watchlist == null) return const SizedBox.shrink();
        final Set<String> selected = watchlist.symbols.toSet();

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Add stocks',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tap a stock to add it to ${watchlist.name}. '
                      'Tap again to remove it.',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 12),
                  itemCount: AppConstants.instruments.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Instrument instrument =
                        AppConstants.instruments[index];
                    final bool added = selected.contains(instrument.symbol);
                    return ListTile(
                      onTap: () => _toggle(context, instrument.symbol, added),
                      title: Text(instrument.symbol,
                          style: AppTextStyles.symbol),
                      subtitle: Text(
                        instrument.name,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          LiveQuoteBuilder(
                            symbol: instrument.symbol,
                            builder: (BuildContext context, Quote quote) =>
                                Text(
                              MoneyFormat.plain(quote.lastTradedPrice),
                              style: AppTextStyles.mono
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            added
                                ? Icons.check_circle
                                : Icons.add_circle_outline,
                            size: 22,
                            color: added
                                ? AppColors.up
                                : AppColors.textSecondary,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggle(BuildContext context, String symbol, bool alreadyAdded) {
    final WatchlistBloc bloc = context.read<WatchlistBloc>();
    if (alreadyAdded) {
      bloc.add(
        WatchlistSymbolRemoved(watchlistId: watchlistId, symbol: symbol),
      );
    } else {
      bloc.add(WatchlistSymbolAdded(watchlistId: watchlistId, symbol: symbol));
    }
  }
}
