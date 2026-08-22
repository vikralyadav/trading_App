# Trading Terminal

A simulated equity trading app for 10 NSE symbols, built with Flutter, BLoC and a
clean-architecture layering. Everything is local and offline-first: a mock market
feed generates prices, and watchlists, wallet, holdings and order history are
persisted to the device.

| Feature | Where it lives |
| --- | --- |
| Watchlists (multiple, reorderable, persisted) | `lib/features/watchlist` |
| Live prices mimic (mock feed + market overview) | `lib/features/market` |
| Buy/Sell ticket (market order, margin checks) | `lib/features/orders` |
| Holdings with live P&L | `lib/features/portfolio` |

---

## Running it

```bash
flutter pub get
flutter run
```

The repo ships `lib/`, `test/` and `web/`. Platform runner folders (`android/`,
`ios/`, `macos/`, …) are generated artefacts, so if you want to run on a device
or simulator, generate them once:

```bash
flutter create . --project-name trading_app --platforms=android,ios
flutter pub get
flutter run
```

For a zero-setup run, the web target works as-is:

```bash
flutter pub get
flutter run -d chrome
```

Tests:

```bash
flutter test
```

Requires a recent Flutter stable (3.27+ — the theme uses `CardThemeData` /
`DialogThemeData`). No code generation, no build_runner, no backend.

---

## Architecture

```
lib/
├── app/                     # composition root: DI, theme, routing, shell
├── core/                    # money, failures, storage, shared widgets
└── features/
    ├── market/              # the price feed and the book
    ├── watchlist/
    ├── portfolio/           # cash + holdings
    └── orders/              # ticket, execution, order book
        ├── domain/          # entities · repository interfaces · use cases
        ├── data/            # models · local data sources · implementations
        └── presentation/    # blocs · pages · widgets
```

Dependencies point inwards. `domain` has no Flutter import and no JSON; `data`
implements the domain's repository interfaces; `presentation` talks to use cases
through blocs. Only `app/di/injector.dart` ever imports a `*_impl.dart`, so
swapping SharedPreferences for Hive or the mock feed for a websocket touches one
file.

### Four decisions worth knowing about

**1. Money is integer paise, never a double.** `core/money/money.dart` stores a
whole number of paise and only exposes integer arithmetic. A price times a
quantity is exact by construction, and `0.1 + 0.2` problems cannot reach the UI.
Positions store *total invested cost* rather than an average price, so a run of
buys at odd prices never accumulates rounding error — the average is derived on
read and rounded only for display.

**2. Ingest is decoupled from delivery.** The feed applies ticks to the in-memory
book the instant they arrive, so an order submitted at any moment is priced at
the true LTP. The repository then flushes to listeners at most once every 50ms
with the latest value per symbol. Pushing the feed from 2 to 20 ticks/sec/stock
(200/sec overall) multiplies the generator's work by ten and the UI's work by
zero. That is the whole answer to the stress requirement.

**3. Rows own their own subscriptions.** A watchlist, market or holdings row is a
widget with no price in it; the live numbers sit inside a `LiveQuoteBuilder`
bound to one symbol. A tick on RELIANCE rebuilds a `Column` inside the RELIANCE
row and marks nothing else dirty. The holdings bloc only handles *ranking and
totals*, and it reuses the previous list instance when the ranking has not
changed so the list itself is not rebuilt on ticks that merely move numbers.

**4. One validator, two callers.** `OrderValidator` defines what a legal order
is. The ticket bloc runs it on every keystroke and every tick to drive inline
errors; `PlaceOrder` runs it again at submission against the authoritative
wallet. The button and the executor cannot disagree.

---

## How the mock feed works

`MockMarketFeed` wakes every 50ms and, per instrument, decides whether it prints
based on the configured rate — so ticks arrive irregularly like a real feed while
the long-run rate is exactly what was asked for. Prints are emitted in batches
(one stream event per pulse, not one per tick). The price walk is bounded and
mean-reverting toward the opening price, so an hour-long session stays in a
believable band.

Tick rate is configurable at runtime from **Market → tune icon**: 1/sec (calm)
through 20/sec per stock (extreme, 200/sec overall), plus pause/resume. The
default is 2/sec per stock. The constants live in
`core/constants/app_constants.dart`.

---

## Feature notes

### Watchlists

Multiple lists with create, rename and delete. Symbols are added from a picker
over the 10 instruments, reordered by dragging the handle, and removed with the
row's ✕. Everything is written through to storage on every mutation, so a restart
restores the lists, their contents *and* their order.

A watchlist stores symbols only — never prices. That is why two lists containing
the same stock always show identical ticks, and why a dragged row cannot carry a
stale price with it: rows are keyed by symbol and hold no price state at all.
Removing a symbol removes the only widget subscribed to it, so it stops receiving
updates immediately.

Tapping any row opens the ticket pre-filled with that stock.

### Live prices

Ten rows with symbol, LTP, change and change %, each flashing green or red for
420ms on a move. The flash is driven by an `AnimationController` through
`AnimatedBuilder`'s `child` slot, so the fade never rebuilds the text it tints.
The list uses a fixed `itemExtent` so off-screen rows cost no layout. Prices are
current when you return to the tab because the feed is app-wide and never tied to
a screen's lifecycle.

### Buy/Sell ticket

Live LTP with the projected order value updating in real time as prices move.
Validation is inline and immediate: fractional, zero, negative and non-numeric
quantities are rejected with a readable message; a buy above the balance and a
sell above the held quantity block submission. On success the wallet and holdings
move, the order is appended to the book, and the confirmation shows the frozen
execution price — plus realised P&L for a sell, measured against the exact cost
basis of the shares sold.

The order executes at the LTP captured at submission, which may differ from the
displayed price by one tick. That is stated on the ticket, because it is how a
market order actually behaves.

### Holdings

Symbol, quantity, average cost, LTP, current value and P&L in ₹ and %, with an
aggregate header for total invested, current value and total P&L. Sortable by
P&L, symbol or current value, defaulting to P&L descending — and the ranking
re-evaluates as prices move, so a row crossing from loss to gain reorders itself.

The header and the rows are computed from the same price snapshot through the
same per-position arithmetic, so the total is always exactly the sum of the rows
on screen.

---

## Persistence

| Data | Key | Written |
| --- | --- | --- |
| Watchlists + selection | `watchlists.v1` | on every mutation |
| Wallet + holdings | `portfolio.v1` | before an order's future completes |
| Order history (last 500) | `orders.v1` | on every fill |
| Last known prices | `market.snapshot.v1` | every 5s and on app pause |
| Tick rate | `settings.tick_rate.v1` | when changed |

Persisting the book means a cold start opens on the last known prices instead of
resetting to the opening prices, and day change survives a restart because it is
always measured against the stored previous close. A corrupt payload is dropped
rather than crashing the launch.

**Feed settings → Reset wallet and holdings** clears the simulation for a fresh
demo run.

---

## Tests

```
test/money_test.dart            exact arithmetic, Indian digit grouping, parsing
test/holding_test.dart          averaging, partial sells, aggregate == sum of rows
test/order_validator_test.dart  quantity and affordability rules
test/place_order_test.dart      execution, rejection paths, realised P&L
```

`place_order_test.dart` runs the real repository implementations against
in-memory data sources and a fake feed — which is the practical payoff of keeping
the storage engine and the price source behind interfaces.

---

## Known limits

- The average price shown on a holding is the rounded quotient of an exact total,
  so `avg × qty` can differ from invested cost by up to a paisa. The books stay
  exact; only the display rounds.
- Orders are market orders only, filled instantly and in full. No limit orders,
  no partial fills, no brokerage or taxes.
- Prices are synthetic. There is no real market data anywhere in this app.
