import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/watchlist.dart';
import '../../blocs/holdings/holdings_bloc.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/watchlist/watchlist_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/change_badge.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/price_flash_cell.dart';
import '../order/order_page.dart';

/// Watchlist screen allowing users to create and manage multiple named
/// watchlists, each containing an ordered list of tracked stocks.
///
/// A [TabController] is rebuilt whenever the number of watchlists changes.
/// Each tab renders a [_WatchlistTab] that reads live prices from [MarketBloc]
/// and stock membership directly from [WatchlistBloc], so added / removed
/// stocks are reflected immediately.
class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  /// The active tab index, preserved across controller rebuilds.
  int _selectedTabIndex = 0;

  /// Snapshot of the previous watchlist list used to detect length changes.
  List<Watchlist> _lastWatchlists = [];

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  /// Rebuilds [_tabController] when the number of watchlists changes.
  /// Also called on the first build so the controller is always initialised.
  void _syncTabController(List<Watchlist> watchlists) {
    final count = watchlists.length;
    final prevCount = _lastWatchlists.length;
    _lastWatchlists = watchlists;

    if (_tabController == null || prevCount != count) {
      final newIndex = _selectedTabIndex.clamp(0, count > 0 ? count - 1 : 0);
      _tabController?.dispose();
      _tabController = TabController(
        length: count,
        vsync: this,
        initialIndex: newIndex,
      );
      _tabController!.addListener(() {
        if (!_tabController!.indexIsChanging) {
          setState(() => _selectedTabIndex = _tabController!.index);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WatchlistBloc, WatchlistState>(
      listenWhen: (_, curr) => curr is WatchlistLoaded,
      listener: (context, state) {
        if (state is WatchlistLoaded) {
          _syncTabController(state.watchlists);
        }
      },
      builder: (context, state) {
        // Also sync on first build so the controller is ready before TabBarView.
        if (state is WatchlistLoaded) {
          _syncTabController(state.watchlists);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlists'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showCreateDialog(context),
                tooltip: 'New Watchlist',
              ),
            ],
            // Tab bar only shown when there is at least one watchlist.
            bottom: state is WatchlistLoaded && state.watchlists.isNotEmpty
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(48),
                    child: _WatchlistTabBar(
                      watchlists: state.watchlists,
                      controller: _tabController,
                      onRename: (id, name) =>
                          _showRenameDialog(context, id, name),
                      onDelete: (id) => _confirmDelete(context, id),
                    ),
                  )
                : null,
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  /// Builds the body depending on the current [WatchlistState].
  Widget _buildBody(BuildContext context, WatchlistState state) {
    if (state is WatchlistLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is WatchlistError) {
      return Center(
        child:
            Text(state.message, style: const TextStyle(color: AppColors.loss)),
      );
    }
    if (state is! WatchlistLoaded) return const SizedBox.shrink();

    if (state.watchlists.isEmpty) {
      return EmptyState(
        icon: Icons.bookmark_border,
        title: 'No watchlists yet',
        subtitle: 'Create a watchlist to track your favourite stocks',
        action: ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Create Watchlist'),
          onPressed: () => _showCreateDialog(context),
        ),
      );
    }

    final ctrl = _tabController;
    if (ctrl == null) return const SizedBox.shrink();

    return TabBarView(
      controller: ctrl,
      children: state.watchlists.map((wl) {
        return _WatchlistTab(
          key: ValueKey(wl.id),
          watchlistId: wl.id,
          onAddStock: () => _showStockPicker(context, wl.id),
        );
      }).toList(),
    );
  }

  // ── Dialogs ────────────────────────────────────────────────────────────────

  /// Shows a dialog to create a new watchlist.
  void _showCreateDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Watchlist'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Watchlist name'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                context.read<WatchlistBloc>().add(WatchlistCreated(name));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  /// Shows a dialog to rename an existing watchlist.
  void _showRenameDialog(BuildContext context, String id, String currentName) {
    final ctrl = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Watchlist'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'New name'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                context.read<WatchlistBloc>().add(WatchlistRenamed(id, name));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  /// Shows a confirmation dialog before deleting a watchlist.
  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Watchlist?'),
        content:
            const Text('This will remove the watchlist and all its stocks.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.loss),
            onPressed: () {
              context.read<WatchlistBloc>().add(WatchlistDeleted(id));
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Opens the stock picker bottom sheet for [watchlistId].
  void _showStockPicker(BuildContext context, String watchlistId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _StockPickerSheet(watchlistId: watchlistId),
    );
  }
}

// ── Tab bar ────────────────────────────────────────────────────────────────────

/// Scrollable tab bar rendered in the [AppBar.bottom] slot.
///
/// Long-pressing a tab opens a bottom sheet with rename and delete actions.
class _WatchlistTabBar extends StatelessWidget {
  final List<Watchlist> watchlists;
  final TabController? controller;
  final void Function(String id, String name) onRename;
  final void Function(String id) onDelete;

  const _WatchlistTabBar({
    required this.watchlists,
    required this.controller,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    if (ctrl == null) return const SizedBox.shrink();

    return TabBar(
      controller: ctrl,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      tabs: watchlists.map((wl) {
        return GestureDetector(
          onLongPress: () => _showOptions(context, wl.id, wl.name),
          child: Tab(text: wl.name),
        );
      }).toList(),
    );
  }

  /// Shows a bottom sheet with rename and delete options for the given watchlist.
  void _showOptions(BuildContext context, String id, String name) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar.
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 4),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppColors.accent),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(ctx);
                onRename(id, name);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.loss),
              title:
                  const Text('Delete', style: TextStyle(color: AppColors.loss)),
              onTap: () {
                Navigator.pop(ctx);
                onDelete(id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── Watchlist tab content ──────────────────────────────────────────────────────

/// Content of a single watchlist tab.
///
/// Reads the symbol list directly from [WatchlistBloc] on each rebuild so it
/// always reflects the latest additions or removals. Live prices come from a
/// nested [BlocBuilder] on [MarketBloc] that rebuilds only when a price for
/// one of the tracked symbols changes.
class _WatchlistTab extends StatelessWidget {
  final String watchlistId;
  final VoidCallback onAddStock;

  const _WatchlistTab({
    super.key,
    required this.watchlistId,
    required this.onAddStock,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      buildWhen: (prev, curr) {
        // Rebuild only when this watchlist's symbol list changes.
        if (prev is WatchlistLoaded && curr is WatchlistLoaded) {
          final prevWl =
              prev.watchlists.where((w) => w.id == watchlistId).firstOrNull;
          final currWl =
              curr.watchlists.where((w) => w.id == watchlistId).firstOrNull;
          if (prevWl == null || currWl == null) return true;
          final ps = prevWl.symbols;
          final cs = currWl.symbols;
          if (ps.length != cs.length) return true;
          for (var i = 0; i < ps.length; i++) {
            if (ps[i] != cs[i]) return true;
          }
          return false;
        }
        return true;
      },
      builder: (context, watchlistState) {
        if (watchlistState is! WatchlistLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final wl = watchlistState.watchlists
            .where((w) => w.id == watchlistId)
            .firstOrNull;

        if (wl == null) return const SizedBox.shrink();

        final symbols = wl.symbols;

        if (symbols.isEmpty) {
          return EmptyState(
            icon: Icons.add_chart,
            title: 'No stocks yet',
            subtitle: 'Add stocks to track their live prices',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Stock'),
              onPressed: onAddStock,
            ),
          );
        }

        return BlocBuilder<MarketBloc, MarketState>(
          // Only rebuild when a tick lands on one of this watchlist's symbols.
          buildWhen: (prev, curr) {
            if (curr is MarketLoaded && prev is MarketLoaded) {
              return curr.lastTick != null &&
                  symbols.contains(curr.lastTick!.symbol);
            }
            return true;
          },
          builder: (context, marketState) {
            final prices = marketState is MarketLoaded
                ? marketState.prices
                : <String, double>{};
            final opens = marketState is MarketLoaded
                ? marketState.openPrices
                : <String, double>{};
            final lastTick =
                marketState is MarketLoaded ? marketState.lastTick : null;

            return ReorderableListView.builder(
              // Explicit drag handles so the footer row is never draggable.
              buildDefaultDragHandles: false,
              padding: EdgeInsets.zero,
              itemCount: symbols.length + 1,
              onReorderItem: (oldIndex, newIndex) {
                // Disallow reordering the footer row.
                if (oldIndex >= symbols.length) return;
                if (newIndex >= symbols.length) {
                  newIndex = symbols.length - 1;
                }
                if (oldIndex == newIndex) return;

                final reordered = List<String>.from(symbols);
                final item = reordered.removeAt(oldIndex);
                reordered.insert(newIndex, item);
                context.read<WatchlistBloc>().add(
                      WatchlistStocksReordered(watchlistId, reordered),
                    );
              },
              itemBuilder: (context, index) {
                // Footer row: Add Stock button (not draggable).
                if (index == symbols.length) {
                  return ListTile(
                    key: const ValueKey('__add__'),
                    leading: const Icon(Icons.add_circle_outline,
                        color: AppColors.primary),
                    title: const Text('Add Stock',
                        style: TextStyle(color: AppColors.primary)),
                    onTap: onAddStock,
                  );
                }

                final symbol = symbols[index];
                final price = prices[symbol] ?? 0.0;
                final open = opens[symbol] ?? price;
                final isLastTick = lastTick?.symbol == symbol;
                final isUp = isLastTick ? lastTick!.isUp : (price >= open);

                return _WatchlistStockRow(
                  key: ValueKey('${watchlistId}_$symbol'),
                  index: index,
                  symbol: symbol,
                  price: price,
                  openPrice: open,
                  isUp: isUp,
                  onTap: () => _openOrder(context, symbol, price),
                  onRemove: () => context.read<WatchlistBloc>().add(
                        WatchlistStockRemoved(watchlistId, symbol),
                      ),
                );
              },
            );
          },
        );
      },
    );
  }

  /// Opens [OrderPage] pre-filled with [symbol] on the buy side.
  void _openOrder(BuildContext context, String symbol, double ltp) {
    final walletState = context.read<WalletBloc>().state;
    final balance = walletState is WalletLoaded ? walletState.balance : 0.0;
    final holdingsState = context.read<HoldingsBloc>().state;
    final heldQty = holdingsState is HoldingsLoaded
        ? (holdingsState.holdings.where((h) => h.symbol == symbol).isNotEmpty
            ? holdingsState.holdings
                .firstWhere((h) => h.symbol == symbol)
                .quantity
            : 0)
        : 0;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderPage(
          symbol: symbol,
          initialSide: OrderSide.buy,
          initialLtp: ltp,
          walletBalance: balance,
          heldQuantity: heldQty,
        ),
      ),
    );
  }
}

// ── Stock row ──────────────────────────────────────────────────────────────────

/// A single draggable stock row inside a watchlist tab.
///
/// Shows symbol, live price and change badge. Flashes on price update via
/// [PriceFlashCell]. Provides an explicit [ReorderableDragStartListener]
/// so only the drag handle icon initiates reordering.
class _WatchlistStockRow extends StatelessWidget {
  /// Position in the list, used by [ReorderableDragStartListener].
  final int index;
  final String symbol;
  final double price;
  final double openPrice;
  final bool isUp;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _WatchlistStockRow({
    super.key,
    required this.index,
    required this.symbol,
    required this.price,
    required this.openPrice,
    required this.isUp,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final change = price - openPrice;
    final changePercent = openPrice != 0 ? (change / openPrice) * 100 : 0.0;

    return PriceFlashCell(
      price: price,
      isUp: isUp,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.divider, width: 0.5),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                // Drag handle — only this widget initiates dragging.
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(Icons.drag_handle,
                        size: 20, color: AppColors.textTertiary),
                  ),
                ),
                // Symbol name.
                Expanded(
                  child: Text(
                    symbol,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Price and change badge.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatPrice(price),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    ChangeBadge(
                        change: change,
                        changePercent: changePercent,
                        compact: true),
                  ],
                ),
                const SizedBox(width: 4),
                // Remove button.
                IconButton(
                  icon: const Icon(Icons.close,
                      size: 16, color: AppColors.textTertiary),
                  onPressed: onRemove,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 28, minHeight: 28),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Stock picker sheet ─────────────────────────────────────────────────────────

/// Bottom sheet for adding stocks to a watchlist.
///
/// Stays open so the user can toggle multiple stocks without reopening.
/// Splits the available stocks into two sections:
/// - **IN WATCHLIST** — already-added stocks shown as cards at the top.
/// - **ADD MORE** — remaining stocks below with an add button.
///
/// The list rebuilds from [WatchlistBloc] live, so added/removed rows
/// update instantly without dismissing the sheet.
class _StockPickerSheet extends StatelessWidget {
  final String watchlistId;

  const _StockPickerSheet({required this.watchlistId});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.45,
      minChildSize: 0.3,
      maxChildSize: 0.75,
      builder: (ctx, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle.
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 4),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header row with title and Done button.
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    const Text(
                      'Add Stocks',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: BlocBuilder<WatchlistBloc, WatchlistState>(
                  buildWhen: (prev, curr) {
                    // Rebuild only when this watchlist's symbol list changes.
                    if (prev is WatchlistLoaded && curr is WatchlistLoaded) {
                      final p = prev.watchlists
                          .where((w) => w.id == watchlistId)
                          .firstOrNull;
                      final c = curr.watchlists
                          .where((w) => w.id == watchlistId)
                          .firstOrNull;
                      if (p == null || c == null) return true;
                      final ps = p.symbols;
                      final cs = c.symbols;
                      if (ps.length != cs.length) return true;
                      for (var i = 0; i < ps.length; i++) {
                        if (ps[i] != cs[i]) return true;
                      }
                      return false;
                    }
                    return true;
                  },
                  builder: (context, state) {
                    final currentSymbols = state is WatchlistLoaded
                        ? (state.watchlists
                                .where((w) => w.id == watchlistId)
                                .firstOrNull
                                ?.symbols ??
                            [])
                        : <String>[];

                    // Split into added / not-added groups.
                    final addedSymbols = AppConstants.stockSymbols
                        .where((s) => currentSymbols.contains(s))
                        .toList();
                    final notAddedSymbols = AppConstants.stockSymbols
                        .where((s) => !currentSymbols.contains(s))
                        .toList();

                    /// Builds a small section header with label and count pill.
                    Widget sectionHeader(String label, int count) => Padding(
                          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                          child: Row(
                            children: [
                              Text(
                                label,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$count',
                                  style: const TextStyle(
                                    color: AppColors.textTertiary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );

                    return ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      children: [
                        // Already-added stocks at the top.
                        if (addedSymbols.isNotEmpty) ...[
                          sectionHeader('IN WATCHLIST', addedSymbols.length),
                          ...addedSymbols.map((symbol) => _StockPickerRow(
                                symbol: symbol,
                                added: true,
                                onAdd: () => context.read<WatchlistBloc>().add(
                                    WatchlistStockAdded(watchlistId, symbol)),
                                onRemove: () => context
                                    .read<WatchlistBloc>()
                                    .add(WatchlistStockRemoved(
                                        watchlistId, symbol)),
                              )),
                        ],
                        // Remaining stocks below.
                        if (notAddedSymbols.isNotEmpty) ...[
                          sectionHeader('ADD MORE', notAddedSymbols.length),
                          ...notAddedSymbols.map((symbol) => _StockPickerRow(
                                symbol: symbol,
                                added: false,
                                onAdd: () => context.read<WatchlistBloc>().add(
                                    WatchlistStockAdded(watchlistId, symbol)),
                                onRemove: () => context
                                    .read<WatchlistBloc>()
                                    .add(WatchlistStockRemoved(
                                        watchlistId, symbol)),
                              )),
                        ],
                      ],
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
}

/// A single row in the stock picker sheet showing live price, change %,
/// and an add/remove toggle button.
///
/// Uses a card style with a green border when [added] is true.
class _StockPickerRow extends StatelessWidget {
  final String symbol;

  /// Whether this stock is currently in the watchlist.
  final bool added;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _StockPickerRow({
    required this.symbol,
    required this.added,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      // Only rebuild when this symbol's price ticks.
      buildWhen: (prev, curr) {
        if (curr is MarketLoaded && prev is MarketLoaded) {
          return curr.lastTick?.symbol == symbol;
        }
        return true;
      },
      builder: (context, marketState) {
        final price =
            marketState is MarketLoaded ? marketState.getPrice(symbol) : 0.0;
        final open = marketState is MarketLoaded
            ? marketState.getOpenPrice(symbol)
            : 0.0;
        final change = price - open;
        final changePct = open != 0 ? (change / open) * 100 : 0.0;
        final isUp = price >= open;
        final changeColor = isUp ? AppColors.gain : AppColors.loss;

        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            // Added stocks get a solid card background with a green border.
            color: added
                ? AppColors.cardBg
                : AppColors.surfaceVariant.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: added
                  ? AppColors.primary.withValues(alpha: 0.45)
                  : AppColors.border,
              width: added ? 1.0 : 0.5,
            ),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            // Symbol with an "Added" pill when already in the watchlist.
            title: Row(
              children: [
                Text(
                  symbol,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (added) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Added',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              formatPrice(price),
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Change percentage.
                Text(
                  '${isUp ? '+' : ''}${changePct.toStringAsFixed(2)}%',
                  style: TextStyle(
                      color: changeColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 10),
                // Add / remove toggle button.
                added
                    ? GestureDetector(
                        onTap: onRemove,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.loss.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.loss.withValues(alpha: 0.4)),
                          ),
                          child: const Icon(Icons.remove,
                              size: 14, color: AppColors.loss),
                        ),
                      )
                    : GestureDetector(
                        onTap: onAdd,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color:
                                    AppColors.primary.withValues(alpha: 0.4)),
                          ),
                          child: const Icon(Icons.add,
                              size: 14, color: AppColors.primary),
                        ),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}
