# Architecture

This document explains the structural decisions made in the Trading App and why they were made.

---

## Table of Contents

1. [Layer Overview](#layer-overview)
2. [Domain Layer](#domain-layer)
3. [Data Layer](#data-layer)
4. [Presentation Layer](#presentation-layer)
5. [BLoC Design](#bloc-design)
6. [Data Flow](#data-flow)
7. [Selective Rebuilds](#selective-rebuilds)
8. [Persistence Design](#persistence-design)
9. [Precision Math](#precision-math)
10. [File Naming Conventions](#file-naming-conventions)

---

## Layer Overview

```
┌─────────────────────────────────────────────────┐
│                 Presentation                    │
│   BLoCs ─── Pages ─── Widgets                   │
└───────────────────┬─────────────────────────────┘
                    │ depends on
┌───────────────────▼─────────────────────────────┐
│                   Domain                        │
│   Entities ─── Repository Interfaces            │
└───────────────────▲─────────────────────────────┘
                    │ implements
┌───────────────────┴─────────────────────────────┐
│                    Data                         │
│   MockMarketFeed ─── Repo Impls ─── Models      │
└─────────────────────────────────────────────────┘
```

Dependencies only point inward. The domain layer has no Flutter imports and no knowledge of SharedPreferences, BLoC, or the mock feed. This means the data and presentation layers can be replaced independently.

---

## Domain Layer

### Entities

| Entity | Purpose |
|---|---|
| `StockTick` | A single price update: symbol, price, prevPrice, timestamp. Derives `change`, `changePercent`, `isUp`. |
| `Watchlist` | A named list of stock symbols with an immutable `copyWith`. |
| `Holding` | A stock position: symbol, quantity, avgCost. Provides `pnl()`, `pnlPercent()`, `currentValue()`. |
| `Order` | An executed simulated order: id, symbol, side, quantity, price, timestamp. |

All entities extend `Equatable` so BLoC state comparisons work correctly without manual `==` overrides.

### Repository Interfaces

Three abstract classes define the persistence and feed contracts:

- `MarketRepository` — tick stream, current/open prices, start/stop/setTickRate, saveTickRate/loadTickRate.
- `PortfolioRepository` — get/save for holdings, orders, and wallet balance.
- `WatchlistRepository` — get/save for watchlists.

BLoCs depend only on these interfaces. Swapping `SharedPreferences` for a database or a real API requires only a new implementation class — no BLoC changes.

---

## Data Layer

### MockMarketFeed

`MockMarketFeed` implements `MarketRepository`. It owns a `StreamController<StockTick>.broadcast()` and a `Timer`.

**Price model per tick:**

```
trend  += random(-0.001, +0.001)   // random drift
trend  *= 0.95                     // mean reversion
noise   = random(-maxFraction, +maxFraction)
change  = trend + noise
newPrice = currentPrice × (1 + change)
newPrice = clamp(newPrice, open × 0.5, open × 2.0)
newPrice = round(newPrice, 2 decimal places)
```

The trend accumulates momentum realistically but cannot run away because it is multiplied by 0.95 each tick. The price floor/ceiling prevents values from drifting outside a sensible range during a session.

The `SharedPreferences` instance is injected at construction so the feed can read and write the tick rate without needing a separate repository.

### Models

`HoldingModel`, `OrderModel`, and `WatchlistModel` each extend their domain entity counterpart. This avoids a separate mapper step while keeping JSON serialisation logic out of the entities. The `fromEntity` factory makes converting domain → model trivial before persistence.

### Repository Implementations

`PortfolioRepositoryImpl` and `WatchlistRepositoryImpl` wrap `SharedPreferences`. Both gracefully return empty lists on a missing or corrupt key rather than throwing, so a first run or a corrupted prefs file does not crash the app.

---

## Presentation Layer

### Pages

| Page | Tab | Key behaviour |
|---|---|---|
| `HomePage` | Home | Dashboard with portfolio card, quick-trade chips, compact market list |
| `MarketPage` | Market | Full stock table, tick-rate dialog |
| `WatchlistPage` | Watchlist | Multi-tab watchlist, stock picker sheet |
| `HoldingsPage` | Holdings | Sorted portfolio list, aggregate summary |
| `OrderPage` | (modal) | Buy/sell form, live LTP/balance/held-qty |
| `OrderConfirmationPage` | (modal) | Post-execution summary |
| `ProfilePage` | Profile | Account stats, wallet bar, feed settings, stock price table |

The shell (`AppShell`) uses an `IndexedStack` so all tabs are built once and kept alive. Switching tabs does not reset scroll position or bloc state.

### Widgets

| Widget | Purpose |
|---|---|
| `PriceFlashCell` | Wraps any child and flashes the background green or red when `price` changes. Uses a single `AnimationController` to fade the colour to transparent. |
| `ChangeBadge` | Renders a coloured change badge. Compact mode: arrow + percentage only. Full mode: absolute change + percentage stacked. |
| `EmptyState` | Centred icon + title + subtitle + optional action widget. Used on every empty list. |
| `StockTile` | A single row in the Market screen. Stateless — receives all data as props. |

---

## BLoC Design

### MarketBloc

```
MarketStarted → start feed → emit MarketLoaded(snapshot)
                           → subscribe tickStream
MarketTickReceived(tick) → update prices map → emit MarketLoaded(newPrices, lastTick: tick)
MarketTickRateChanged(ms) → feed.setTickIntervalMs(ms) → emit updated tickIntervalMs
MarketStopped → feed.stop() → cancel subscription
```

`lastTick` in the state is what allows other consumers to know which symbol just moved and in which direction, without re-broadcasting the entire price map on each tick. It is used by `PriceFlashCell` and watchlist row builders to decide flash colour.

### WatchlistBloc

All mutations follow the optimistic-update pattern:

```
emit WatchlistLoaded(updated)   // UI updates immediately
await _repository.save(updated) // then persist
```

This keeps the UI snappy even though SharedPreferences writes are async.

### HoldingsBloc

`HoldingsBloc` does not subscribe to `MarketBloc` directly. Instead, `HoldingsPage` subscribes to `MarketBloc`'s stream in `initState` and forwards `HoldingsUpdated(holdings, prices)` to `HoldingsBloc` on each market state change. This keeps the bloc dependency graph acyclic.

### OrderBloc

The order form subscribes to three streams in `OrderPage.initState`:

```
MarketBloc  → OrderPriceUpdated(tick.price)      // live LTP
WalletBloc  → OrderBalanceUpdated(balance)       // live available balance
HoldingsBloc → OrderHeldQuantityUpdated(qty)     // live held quantity
```

This means the validation on the form always uses the most current figures, even if the user placed a different order from another screen while this form was open.

### WalletBloc

Intentionally thin. It just holds the current balance and exposes it to any widget that needs it (order form, wallet bar, home portfolio card). The actual balance arithmetic is done in `OrderBloc._onSubmitted` which re-reads the persisted balance before computing the new value.

---

## Data Flow

### Price tick → UI update

```
MockMarketFeed (Timer)
  │ StockTick via Stream
  ▼
MarketBloc._onTickReceived
  │ emits MarketLoaded(prices, lastTick)
  ├──▶ MarketPage (ListView.builder via BlocBuilder)
  │       only the tile matching lastTick.symbol receives a changed prop
  │
  ├──▶ WatchlistPage._WatchlistTab (BlocBuilder on MarketBloc)
  │       buildWhen: lastTick.symbol in this watchlist's symbols
  │
  ├──▶ HoldingsPage (StreamSubscription → HoldingsBloc)
  │       forwards prices → HoldingsBloc re-emits HoldingsLoaded(prices)
  │       → _HoldingRow recalculates P&L
  │
  └──▶ OrderPage (StreamSubscription → OrderBloc)
          OrderPriceUpdated → OrderFormState.ltp updated
```

### Order execution

```
User taps Submit
  │
  OrderBloc._onSubmitted
  │ 1. validate quantity, balance / held qty
  │ 2. emit OrderProcessing
  │ 3. load holdings, orders, balance from storage
  │ 4. compute new holdings, new balance
  │ 5. save holdings, orders, balance
  │ 6. emit OrderSuccess
  │
  OrderPage listener
  │ WalletBloc ← WalletUpdated(newBalance)
  │ HoldingsBloc ← HoldingsUpdated(updatedHoldings, prices)
  └─▶ navigate to OrderConfirmationPage
```

---

## Selective Rebuilds

Unnecessary rebuilds are the main cause of jank at high tick rates. The app uses three mechanisms to avoid them:

**1. `BlocBuilder.buildWhen`**

```dart
// WatchlistTab only rebuilds when ITS symbol list changes
buildWhen: (prev, curr) {
  if (prev is WatchlistLoaded && curr is WatchlistLoaded) {
    final ps = prev.watchlists.where((w) => w.id == id).first.symbols;
    final cs = curr.watchlists.where((w) => w.id == id).first.symbols;
    if (ps.length != cs.length) return true;
    for (var i = 0; i < ps.length; i++) {
      if (ps[i] != cs[i]) return true;
    }
    return false;
  }
  return true;
}
```

Note: `List` equality in Dart is reference equality, not content equality. Using `!=` on two list objects always returns `true` even when their contents are identical. All `buildWhen` closures in the app use explicit element-by-element comparison to avoid spurious rebuilds.

**2. `BlocConsumer.listenWhen` + local `setState`**

The `MarketPage` and `HomePage` market list use a `BlocConsumer` that only sets `_lastUpdatedSymbol` via `setState` when the tick changes. The `ListView.builder` itself does not rebuild on every state — only the specific `StockTile` whose `price` prop changed will be rebuilt by Flutter's reconciler (via `ValueKey`).

**3. `PriceFlashCell` child passthrough**

```dart
AnimatedBuilder(
  animation: _colorAnimation,
  builder: (context, child) => Container(color: _colorAnimation.value, child: child),
  child: widget.child,  // child built once, not on every animation frame
)
```

Passing `child` through `AnimatedBuilder` means the child widget tree is only built once; only the `Container`'s colour changes on each animation frame.

---

## Persistence Design

A single `SharedPreferences` instance is created in `main()` and passed to both `MockMarketFeed` and both repository implementations. This avoids multiple `getInstance()` calls which could theoretically return stale data between awaits.

Data is stored as:
- **JSON strings** for lists (watchlists, holdings, orders) — simple to debug and version.
- **`double`** for the wallet balance via `setDouble`/`getDouble`.
- **`int`** for the tick rate via `setInt`/`getInt`.

All keys are versioned (`_v1` suffix) so a future breaking schema change can be introduced with a new key while gracefully ignoring the old data.

---

## Precision Math

Flutter's `double` arithmetic can produce values like `0.10000000000000001` for `0.1 + 0.0`. In a trading UI this would show as a visible rounding error on price or balance displays.

The `decimal` package provides arbitrary-precision arithmetic. All order value calculations go through the helper functions in `formatting.dart`:

```dart
double preciseMultiply(double a, double b)  // qty × price
double preciseSubtract(double a, double b)  // balance − cost
double preciseAdd(double a, double b)       // balance + proceeds
double computeAvgCost(int existingQty, double existingAvg, int newQty, double newPrice)
```

Each function converts to `Decimal` via `toStringAsFixed(6)` (preserving 6 significant decimal places), performs the operation, then returns a `double`. The 6-decimal intermediate precision is more than sufficient for prices in the range ₹100 – ₹10,000.

Prices from the feed are rounded to 2 decimal places inside `MockMarketFeed._tickSymbol` before emission, so displayed values are always clean without extra formatting effort.

---

## File Naming Conventions

| Pattern | Example |
|---|---|
| `snake_case` for all Dart files | `mock_market_feed.dart` |
| `_bloc.dart` / `_event.dart` / `_state.dart` for BLoC files | `watchlist_bloc.dart` |
| `_page.dart` for full screens | `holdings_page.dart` |
| `_model.dart` for data-layer serialisation wrappers | `holding_model.dart` |
| `_repository.dart` for domain interfaces | `watchlist_repository.dart` |
| `_repository_impl.dart` for implementations | `watchlist_repository_impl.dart` |
| Private widget classes prefixed with `_` | `_WatchlistTab`, `_HoldingRow` |
| Public reusable widgets in `widgets/` | `PriceFlashCell`, `ChangeBadge` |
