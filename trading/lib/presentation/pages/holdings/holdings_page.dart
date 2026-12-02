import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../../../domain/entities/holding.dart';
import '../../../domain/entities/order.dart';
import '../../blocs/holdings/holdings_bloc.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/price_flash_cell.dart';
import '../order/order_page.dart';

class HoldingsPage extends StatefulWidget {
  const HoldingsPage({super.key});

  @override
  State<HoldingsPage> createState() => _HoldingsPageState();
}

class _HoldingsPageState extends State<HoldingsPage> {
  StreamSubscription<MarketState>? _marketSub;

  @override
  void initState() {
    super.initState();
    // Forward market price ticks to holdings bloc
    _marketSub = context.read<MarketBloc>().stream.listen((state) {
      if (!mounted) return;
      if (state is MarketLoaded) {
        final holdingsState = context.read<HoldingsBloc>().state;
        if (holdingsState is HoldingsLoaded) {
          context.read<HoldingsBloc>().add(HoldingsUpdated(
                holdings: holdingsState.holdings,
                prices: state.prices,
              ));
        }
      }
    });
  }

  @override
  void dispose() {
    _marketSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Holdings'),
        actions: [
          BlocBuilder<HoldingsBloc, HoldingsState>(
            builder: (context, state) {
              if (state is! HoldingsLoaded || state.holdings.isEmpty) {
                return const SizedBox.shrink();
              }
              return _SortButton(currentSort: state.sortBy);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<HoldingsBloc, HoldingsState>(
        builder: (context, state) {
          if (state is HoldingsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is HoldingsError) {
            return Center(
              child: Text(state.message,
                  style: const TextStyle(color: AppColors.loss)),
            );
          }
          if (state is! HoldingsLoaded || state.holdings.isEmpty) {
            return const EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No holdings yet',
              subtitle: 'Buy stocks to build your portfolio',
            );
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _PortfolioSummary(state: state),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      const Text(
                        'Your Stocks',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${state.holdings.length} stocks',
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final sorted = state.sorted;
                    final holding = sorted[index];
                    final ltp = state.ltp(holding.symbol);
                    return _HoldingRow(
                      key: ValueKey(holding.symbol),
                      holding: holding,
                      ltp: ltp,
                      onTap: () => _openOrder(context, holding, ltp),
                    );
                  },
                  childCount: state.sorted.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }

  void _openOrder(BuildContext context, Holding holding, double ltp) {
    final walletState = context.read<WalletBloc>().state;
    final balance = walletState is WalletLoaded ? walletState.balance : 0.0;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderPage(
          symbol: holding.symbol,
          initialSide: OrderSide.sell,
          initialLtp: ltp,
          walletBalance: balance,
          heldQuantity: holding.quantity,
        ),
      ),
    );
  }
}

class _PortfolioSummary extends StatelessWidget {
  final HoldingsLoaded state;
  const _PortfolioSummary({required this.state});

  @override
  Widget build(BuildContext context) {
    final pnlPositive = state.totalPnL >= 0;
    final pnlColor = pnlPositive ? AppColors.gain : AppColors.loss;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Portfolio Summary',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                letterSpacing: 0.8),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Current Value',
                        style: TextStyle(
                            color: AppColors.textTertiary, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(
                      formatAmount(state.totalCurrentValue),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Icon(
                        pnlPositive ? Icons.arrow_upward : Icons.arrow_downward,
                        color: pnlColor,
                        size: 14,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        formatPnL(state.totalPnL),
                        style: TextStyle(
                          color: pnlColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '(${formatPercent(state.totalPnLPercent)})',
                    style: TextStyle(color: pnlColor, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: 'Invested',
                  value: formatAmount(state.totalInvested),
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: 'P&L',
                  value: formatPnL(state.totalPnL),
                  valueColor: pnlColor,
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: 'P&L %',
                  value: formatPercent(state.totalPnLPercent),
                  valueColor: pnlColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryItem(
      {required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _HoldingRow extends StatelessWidget {
  final Holding holding;
  final double ltp;
  final VoidCallback onTap;

  const _HoldingRow({
    super.key,
    required this.holding,
    required this.ltp,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pnl = holding.pnl(ltp);
    final pnlPercent = holding.pnlPercent(ltp);
    final currentValue = holding.currentValue(ltp);
    final isPositive = pnl >= 0;
    final pnlColor = isPositive ? AppColors.gain : AppColors.loss;

    return PriceFlashCell(
      price: ltp,
      isUp: isPositive,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          holding.symbol,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${holding.quantity} shares · Avg ${formatPrice(holding.avgCost)}',
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatAmount(currentValue),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'LTP ${formatPrice(ltp)}',
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 11,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: pnlColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositive
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: pnlColor,
                          size: 11,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${formatPnL(pnl)} (${formatPercent(pnlPercent)})',
                          style: TextStyle(
                            color: pnlColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Invested: ${formatAmount(holding.invested)}',
                    style: const TextStyle(
                        color: AppColors.textTertiary, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  final HoldingsSortBy currentSort;
  const _SortButton({required this.currentSort});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<HoldingsSortBy>(
      icon: const Icon(Icons.sort, color: AppColors.primary),
      color: AppColors.surface,
      onSelected: (sort) {
        context.read<HoldingsBloc>().add(HoldingsSortChanged(sort));
      },
      itemBuilder: (_) => [
        _menuItem(HoldingsSortBy.pnl, 'P&L', currentSort),
        _menuItem(HoldingsSortBy.symbol, 'Symbol', currentSort),
        _menuItem(HoldingsSortBy.currentValue, 'Current Value', currentSort),
      ],
    );
  }

  PopupMenuItem<HoldingsSortBy> _menuItem(
      HoldingsSortBy sort, String label, HoldingsSortBy current) {
    return PopupMenuItem(
      value: sort,
      child: Row(
        children: [
          Icon(
            Icons.check,
            size: 16,
            color: current == sort ? AppColors.primary : Colors.transparent,
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
