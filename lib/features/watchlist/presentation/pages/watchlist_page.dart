import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/watchlist.dart';
import '../bloc/watchlist_bloc.dart';
import '../widgets/symbol_picker_sheet.dart';
import '../widgets/watchlist_name_dialog.dart';
import '../widgets/watchlist_row.dart';
import '../widgets/watchlist_tab_bar.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WatchlistBloc, WatchlistState>(
      listenWhen: (WatchlistState previous, WatchlistState current) =>
          current.errorMessage != null &&
          current.errorMessage != previous.errorMessage,
      listener: (BuildContext context, WatchlistState state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        context.read<WatchlistBloc>().add(const WatchlistMessageCleared());
      },
      builder: (BuildContext context, WatchlistState state) {
        final Watchlist? selected = state.selected;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlists'),
            actions: <Widget>[
              if (selected != null)
                IconButton(
                  tooltip: 'Add stocks',
                  onPressed: () => SymbolPickerSheet.show(context, selected.id),
                  icon: const Icon(Icons.add),
                ),
              if (selected != null)
                PopupMenuButton<String>(
                  tooltip: 'Manage watchlist',
                  onSelected: (String action) =>
                      _onMenuAction(context, action, selected),
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'rename',
                      child: Text('Rename watchlist'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Delete watchlist'),
                    ),
                  ],
                ),
            ],
          ),
          body: _body(context, state, selected),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    WatchlistState state,
    Watchlist? selected,
  ) {
    if (state.status == WatchlistStatus.initial ||
        state.status == WatchlistStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.watchlists.isEmpty) {
      return EmptyState(
        icon: Icons.bookmark_border,
        title: 'No watchlists yet',
        message: 'Create a watchlist to follow the stocks you care about.',
        action: FilledButton(
          onPressed: () => _createWatchlist(context),
          style: FilledButton.styleFrom(minimumSize: const Size(200, 46)),
          child: const Text('Create watchlist'),
        ),
      );
    }

    return Column(
      children: <Widget>[
        WatchlistTabBar(
          watchlists: state.watchlists,
          selectedId: selected?.id,
          onSelected: (String id) =>
              context.read<WatchlistBloc>().add(WatchlistSelected(id)),
          onCreate: () => _createWatchlist(context),
        ),
        const SectionHeader(
          children: <Widget>[
            SizedBox(width: 30),
            Expanded(child: Text('SYMBOL')),
            Text('LTP / CHANGE'),
            SizedBox(width: 44),
          ],
        ),
        Expanded(
          child: selected == null || selected.isEmpty
              ? EmptyState(
                  icon: Icons.playlist_add,
                  title: 'This watchlist is empty',
                  message:
                      'Add a few of the 10 tradable stocks to start tracking '
                      'their live prices.',
                  action: FilledButton(
                    onPressed: selected == null
                        ? null
                        : () => SymbolPickerSheet.show(context, selected.id),
                    style:
                        FilledButton.styleFrom(minimumSize: const Size(200, 46)),
                    child: const Text('Add stocks'),
                  ),
                )
              : _list(context, selected),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, Watchlist watchlist) {
    return ReorderableListView.builder(
      // Handles are explicit: a long-press anywhere would fight with tap-to-
      // trade on a row the user is trying to open.
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: watchlist.symbols.length,
      proxyDecorator: (Widget child, int index, Animation<double> animation) =>
          Material(
        color: AppColors.surfaceRaised,
        elevation: 6,
        child: child,
      ),
      onReorder: (int oldIndex, int newIndex) {
        // ReorderableListView reports the target index *before* the dragged row
        // is removed, so shift it down when moving forward.
        final int target = newIndex > oldIndex ? newIndex - 1 : newIndex;
        context.read<WatchlistBloc>().add(
              WatchlistSymbolsReordered(
                watchlistId: watchlist.id,
                oldIndex: oldIndex,
                newIndex: target,
              ),
            );
      },
      itemBuilder: (BuildContext context, int index) {
        final String symbol = watchlist.symbols[index];
        return WatchlistRow(
          // Keying by symbol keeps each row bound to its own price stream
          // across reorders.
          key: ValueKey<String>('${watchlist.id}:$symbol'),
          symbol: symbol,
          index: index,
          onTap: () => Navigator.of(context).push(
            AppRouter.ticket(symbol: symbol),
          ),
          onRemove: () => context.read<WatchlistBloc>().add(
                WatchlistSymbolRemoved(
                  watchlistId: watchlist.id,
                  symbol: symbol,
                ),
              ),
        );
      },
    );
  }

  Future<void> _createWatchlist(BuildContext context) async {
    final WatchlistBloc bloc = context.read<WatchlistBloc>();
    final String? name = await WatchlistNameDialog.show(
      context,
      title: 'New watchlist',
      actionLabel: 'Create',
    );
    if (name != null) bloc.add(WatchlistCreated(name));
  }

  Future<void> _onMenuAction(
    BuildContext context,
    String action,
    Watchlist watchlist,
  ) async {
    final WatchlistBloc bloc = context.read<WatchlistBloc>();
    if (action == 'rename') {
      final String? name = await WatchlistNameDialog.show(
        context,
        title: 'Rename watchlist',
        actionLabel: 'Save',
        initialValue: watchlist.name,
      );
      if (name != null) {
        bloc.add(WatchlistRenamed(id: watchlist.id, name: name));
      }
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Delete ${watchlist.name}?'),
        content: const Text(
          'The watchlist and its stocks are removed from this device. '
          'Your holdings and orders are not affected.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.down,
              foregroundColor: Colors.white,
              minimumSize: const Size(96, 40),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) bloc.add(WatchlistDeleted(watchlist.id));
  }
}
