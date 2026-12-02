import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../../blocs/holdings/holdings_bloc.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';

/// Profile screen showing account summary, wallet status, feed settings,
/// and a live price table for all 10 tracked stocks.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        children: [
          _ProfileHeader(),
          const SizedBox(height: 8),
          _AccountStats(),
          const SizedBox(height: 8),
          _WalletSection(),
          const SizedBox(height: 8),
          _FeedSettings(),
          const SizedBox(height: 8),
          _StockInfoSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Profile header ────────────────────────────────────────────────────────────

/// Card showing the mock account avatar, display name, email and account type.
class _ProfileHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          // Gradient avatar circle.
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'T',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Trader',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'trader@mock.in',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 6),
                // Account type badge.
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: const Text(
                    'Mock Account',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Account stats ─────────────────────────────────────────────────────────────

/// Three-card row showing holdings count, total invested, and total P&L.
class _AccountStats extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<HoldingsBloc, HoldingsState>(
        builder: (context, holdingsState) {
          final holdings =
              holdingsState is HoldingsLoaded ? holdingsState.holdings : [];
          final totalInvested = holdingsState is HoldingsLoaded
              ? holdingsState.totalInvested
              : 0.0;
          final totalPnL =
              holdingsState is HoldingsLoaded ? holdingsState.totalPnL : 0.0;
          final pnlPct = holdingsState is HoldingsLoaded
              ? holdingsState.totalPnLPercent
              : 0.0;
          final pnlColor = totalPnL >= 0 ? AppColors.gain : AppColors.loss;

          return Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Holdings',
                  value: '${holdings.length}',
                  sub: 'stocks',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.savings_outlined,
                  label: 'Invested',
                  value: formatAmount(totalInvested),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: totalPnL >= 0 ? Icons.trending_up : Icons.trending_down,
                  label: 'P&L',
                  value: formatPnL(totalPnL),
                  sub: formatPercent(pnlPct),
                  valueColor: totalInvested > 0 ? pnlColor : null,
                  subColor: totalInvested > 0 ? pnlColor : null,
                  iconColor: totalInvested > 0 ? pnlColor : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A compact card used in [_AccountStats].
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? sub;
  final Color? valueColor;
  final Color? subColor;
  final Color? iconColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.sub,
    this.valueColor,
    this.subColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor ?? AppColors.accent),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (sub != null)
            Text(
              sub!,
              style: TextStyle(
                  color: subColor ?? AppColors.textTertiary, fontSize: 10),
            ),
        ],
      ),
    );
  }
}

// ── Wallet section ────────────────────────────────────────────────────────────

/// Wallet balance card with a linear usage bar.
class _WalletSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('WALLET'),
          const SizedBox(height: 8),
          BlocBuilder<WalletBloc, WalletState>(
            builder: (context, state) {
              final balance = state is WalletLoaded ? state.balance : 0.0;
              // Amount deployed = initial balance minus current balance.
              final used = AppConstants.initialWalletBalance - balance;
              final usedPct = AppConstants.initialWalletBalance > 0
                  ? (used / AppConstants.initialWalletBalance).clamp(0.0, 1.0)
                  : 0.0;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Available Balance',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        Text(
                          formatAmount(balance),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Usage progress bar.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: usedPct,
                        minHeight: 6,
                        backgroundColor: AppColors.surfaceVariant,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.accent),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Used: ${formatAmount(used)}',
                          style: const TextStyle(
                              color: AppColors.textTertiary, fontSize: 11),
                        ),
                        Text(
                          'Total: ${formatAmount(AppConstants.initialWalletBalance)}',
                          style: const TextStyle(
                              color: AppColors.textTertiary, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Feed settings ─────────────────────────────────────────────────────────────

/// Read-only display of the current mock feed configuration.
class _FeedSettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('FEED SETTINGS'),
          const SizedBox(height: 8),
          BlocBuilder<MarketBloc, MarketState>(
            builder: (context, state) {
              final ms = state is MarketLoaded ? state.tickIntervalMs : 500;
              final ticksPerSec = ms > 0 ? (1000 / ms).toStringAsFixed(1) : '0';

              return Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.speed,
                      label: 'Tick Interval',
                      value: '${ms}ms',
                    ),
                    const Divider(height: 1),
                    _InfoRow(
                      icon: Icons.sync,
                      label: 'Ticks / second',
                      value: ticksPerSec,
                    ),
                    const Divider(height: 1),
                    _InfoRow(
                      icon: Icons.bar_chart,
                      label: 'Stocks tracked',
                      value: '${AppConstants.stockSymbols.length}',
                    ),
                    const Divider(height: 1),
                    _InfoRow(
                      icon: Icons.wifi,
                      label: 'Feed status',
                      value: 'Live',
                      valueColor: AppColors.gain,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Stock info ────────────────────────────────────────────────────────────────

/// Live price table for all 10 available stocks.
class _StockInfoSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('AVAILABLE STOCKS'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: BlocBuilder<MarketBloc, MarketState>(
              builder: (context, state) {
                return Column(
                  children:
                      AppConstants.stockSymbols.asMap().entries.map((entry) {
                    final i = entry.key;
                    final symbol = entry.value;
                    final price = state is MarketLoaded
                        ? state.getPrice(symbol)
                        : AppConstants.initialPrices[symbol]!;
                    final open = state is MarketLoaded
                        ? state.getOpenPrice(symbol)
                        : AppConstants.initialPrices[symbol]!;
                    final change = price - open;
                    final changePct = open != 0 ? (change / open) * 100 : 0.0;
                    final isUp = price >= open;

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          child: Row(
                            children: [
                              Text(
                                symbol,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                formatPrice(price),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 72,
                                child: Text(
                                  '${isUp ? '+' : ''}${changePct.toStringAsFixed(2)}%',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color:
                                        isUp ? AppColors.gain : AppColors.loss,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < AppConstants.stockSymbols.length - 1)
                          const Divider(height: 1),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

/// A small all-caps section label used to separate profile screen sections.
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textTertiary,
        fontSize: 11,
        letterSpacing: 1,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// A labelled icon-value row used inside the feed settings card.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textTertiary),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
