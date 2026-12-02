import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../../../domain/entities/order.dart';
import '../../blocs/holdings/holdings_bloc.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/change_badge.dart';
import '../../widgets/common/price_flash_cell.dart';
import '../order/order_page.dart';

/// Home screen providing a dashboard overview of the user's portfolio
/// and a compact live market list.
///
/// Contains:
/// - A greeting header with a feed-alive indicator.
/// - A portfolio card showing net worth, available balance, invested and P&L.
/// - A quick-trade chip bar for one-tap access to each stock's order ticket.
/// - A market overview list with live price flashing.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _HomeHeader()),
            SliverToBoxAdapter(child: _PortfolioCard()),
            SliverToBoxAdapter(child: _QuickActions()),
            SliverToBoxAdapter(child: _MarketOverviewSection()),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

/// Top bar with a time-based greeting and a live-feed status pill.
class _HomeHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 2),
              const Text(
                'Trader',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Green pill indicating the mock feed is running.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.gain,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Live',
                  style: TextStyle(
                      color: AppColors.gain,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Returns a greeting appropriate to the current hour.
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

// ── Portfolio card ────────────────────────────────────────────────────────────

/// Gradient card showing net worth and a three-column stat breakdown.
class _PortfolioCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: BlocBuilder<HoldingsBloc, HoldingsState>(
        builder: (context, holdingsState) {
          return BlocBuilder<WalletBloc, WalletState>(
            builder: (context, walletState) {
              final balance =
                  walletState is WalletLoaded ? walletState.balance : 0.0;
              final totalInvested = holdingsState is HoldingsLoaded
                  ? holdingsState.totalInvested
                  : 0.0;
              final totalCurrentValue = holdingsState is HoldingsLoaded
                  ? holdingsState.totalCurrentValue
                  : 0.0;
              final totalPnL = holdingsState is HoldingsLoaded
                  ? holdingsState.totalPnL
                  : 0.0;
              final totalPnLPct = holdingsState is HoldingsLoaded
                  ? holdingsState.totalPnLPercent
                  : 0.0;
              // Net worth = cash balance + portfolio market value.
              final netWorth = balance + totalCurrentValue;
              final pnlPositive = totalPnL >= 0;
              final pnlColor = pnlPositive ? AppColors.gain : AppColors.loss;

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A2A1A), Color(0xFF0D1A14)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Net Worth',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatAmount(netWorth),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Three-column stat row.
                    Row(
                      children: [
                        Expanded(
                          child: _CardStat(
                            label: 'Available',
                            value: formatAmount(balance),
                          ),
                        ),
                        Expanded(
                          child: _CardStat(
                            label: 'Invested',
                            value: formatAmount(totalInvested),
                          ),
                        ),
                        Expanded(
                          child: _CardStat(
                            label: 'P&L',
                            value: formatPnL(totalPnL),
                            valueColor: totalInvested > 0 ? pnlColor : null,
                            subValue: totalInvested > 0
                                ? formatPercent(totalPnLPct)
                                : null,
                            subColor: pnlColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// A labelled stat cell used inside [_PortfolioCard].
class _CardStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final String? subValue;
  final Color? subColor;

  const _CardStat({
    required this.label,
    required this.value,
    this.valueColor,
    this.subValue,
    this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textTertiary, fontSize: 10)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (subValue != null)
          Text(
            subValue!,
            style: TextStyle(
                color: subColor ?? AppColors.textTertiary, fontSize: 10),
          ),
      ],
    );
  }
}

// ── Quick actions ─────────────────────────────────────────────────────────────

/// Horizontally scrollable chip bar for one-tap access to each stock's
/// order ticket. Each chip shows the symbol and a direction arrow.
class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'QUICK TRADE',
            style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: AppConstants.stockSymbols.map((symbol) {
                return _QuickChip(symbol: symbol);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single quick-trade chip that updates its direction arrow on each tick
/// for the matching symbol.
class _QuickChip extends StatelessWidget {
  final String symbol;
  const _QuickChip({required this.symbol});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      // Only rebuild when this symbol receives a tick.
      buildWhen: (prev, curr) {
        if (curr is MarketLoaded && prev is MarketLoaded) {
          return curr.lastTick?.symbol == symbol;
        }
        return true;
      },
      builder: (context, state) {
        final price = state is MarketLoaded ? state.getPrice(symbol) : 0.0;
        final open = state is MarketLoaded ? state.getOpenPrice(symbol) : 0.0;
        final isUp = price >= open;
        final color = isUp ? AppColors.gain : AppColors.loss;

        return GestureDetector(
          onTap: () => _openOrder(context, symbol, price),
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  symbol,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                Icon(
                  isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  color: color,
                  size: 16,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Opens [OrderPage] for [symbol] on the buy side.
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
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => OrderPage(
        symbol: symbol,
        initialSide: OrderSide.buy,
        initialLtp: ltp,
        walletBalance: balance,
        heldQuantity: heldQty,
      ),
    ));
  }
}

// ── Market overview ───────────────────────────────────────────────────────────

/// Compact market list showing all 10 stocks with live prices and flashing.
///
/// Uses [BlocConsumer] to track only the last-updated symbol for flash
/// direction, while the full rebuild is triggered by [BlocBuilder].
class _MarketOverviewSection extends StatefulWidget {
  @override
  State<_MarketOverviewSection> createState() => _MarketOverviewSectionState();
}

class _MarketOverviewSectionState extends State<_MarketOverviewSection> {
  /// Symbol that received the most recent tick.
  String? _lastSymbol;

  /// Whether the last tick on [_lastSymbol] was upward.
  bool _lastIsUp = true;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MarketBloc, MarketState>(
      listenWhen: (p, c) =>
          c is MarketLoaded && p is MarketLoaded && c.lastTick != p.lastTick,
      listener: (context, state) {
        if (state is MarketLoaded && state.lastTick != null) {
          setState(() {
            _lastSymbol = state.lastTick!.symbol;
            _lastIsUp = state.lastTick!.isUp;
          });
        }
      },
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'MARKET',
                    style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  if (state is MarketLoaded)
                    Text(
                      '${state.tickIntervalMs}ms feed',
                      style: const TextStyle(
                          color: AppColors.textTertiary, fontSize: 10),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (state is! MarketLoaded)
                const Center(child: CircularProgressIndicator())
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: AppConstants.stockSymbols.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final symbol = AppConstants.stockSymbols[i];
                    final price = state.getPrice(symbol);
                    final open = state.getOpenPrice(symbol);
                    final change = price - open;
                    final changePct = open != 0 ? (change / open) * 100 : 0.0;
                    final isUpdated = _lastSymbol == symbol;
                    final isUp = isUpdated ? _lastIsUp : (price >= open);

                    return PriceFlashCell(
                      key: ValueKey('home_$symbol'),
                      price: price,
                      isUp: isUp,
                      child: _HomeStockRow(
                        symbol: symbol,
                        price: price,
                        change: change,
                        changePct: changePct,
                        isUp: isUp,
                        onTap: () => _openOrder(context, symbol, price),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  /// Opens [OrderPage] for [symbol].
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
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => OrderPage(
        symbol: symbol,
        initialSide: OrderSide.buy,
        initialLtp: ltp,
        walletBalance: balance,
        heldQuantity: heldQty,
      ),
    ));
  }
}

/// A compact stock row used inside the home market overview list.
class _HomeStockRow extends StatelessWidget {
  final String symbol;
  final double price;
  final double change;
  final double changePct;
  final bool isUp;
  final VoidCallback onTap;

  const _HomeStockRow({
    required this.symbol,
    required this.price,
    required this.change,
    required this.changePct,
    required this.isUp,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            // Symbol avatar chip.
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: Text(
                symbol.substring(0, symbol.length > 3 ? 3 : symbol.length),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Symbol name.
            Expanded(
              child: Text(
                symbol,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                ChangeBadge(
                    change: change, changePercent: changePct, compact: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
