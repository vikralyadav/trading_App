import 'package:flutter/material.dart';

import '../features/market/presentation/pages/market_page.dart';
import '../features/orders/presentation/pages/order_history_page.dart';
import '../features/portfolio/presentation/pages/holdings_page.dart';
import '../features/watchlist/presentation/pages/watchlist_page.dart';

/// The shell. Tabs are kept alive in an [IndexedStack] so switching back to a
/// screen does not tear down its stream subscriptions and re-run its
/// animations — and so prices on a returning tab are already current.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const List<Widget> _tabs = <Widget>[
    WatchlistPage(),
    MarketPage(),
    HoldingsPage(),
    OrderHistoryPage(embedded: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int value) => setState(() => _index = value),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Watchlists',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Holdings',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
