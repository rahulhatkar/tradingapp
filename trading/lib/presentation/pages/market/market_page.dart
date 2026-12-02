import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/order.dart';
import '../../blocs/holdings/holdings_bloc.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/market/stock_tile.dart';
import '../order/order_page.dart';

/// Market overview screen showing live prices for all 10 stocks.
///
/// A single [BlocConsumer] on [MarketBloc] is used so only the symbol whose
/// price changed triggers a [setState] update on [_lastUpdatedSymbol], and
/// individual [StockTile] widgets are rebuilt only when their own price prop
/// differs (Flutter's element diffing handles this via [ValueKey]).
class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  /// Symbol that received the most recent tick, used to decide flash direction.
  String? _lastUpdatedSymbol;

  /// Whether the last tick on [_lastUpdatedSymbol] was upward.
  bool _lastIsUp = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: [
          // Tick-rate control button shown in the app bar.
          BlocBuilder<MarketBloc, MarketState>(
            builder: (context, state) {
              if (state is MarketLoaded) {
                return _TickRateButton(tickIntervalMs: state.tickIntervalMs);
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocConsumer<MarketBloc, MarketState>(
        // Only listen when a new tick arrives.
        listenWhen: (prev, curr) {
          if (curr is MarketLoaded && prev is MarketLoaded) {
            return curr.lastTick != prev.lastTick;
          }
          return false;
        },
        listener: (context, state) {
          // Record which symbol ticked so the matching tile knows its direction.
          if (state is MarketLoaded && state.lastTick != null) {
            setState(() {
              _lastUpdatedSymbol = state.lastTick!.symbol;
              _lastIsUp = state.lastTick!.isUp;
            });
          }
        },
        builder: (context, state) {
          if (state is MarketInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is! MarketLoaded) {
            return const EmptyState(
              icon: Icons.bar_chart,
              title: 'Market data unavailable',
              subtitle: 'Could not load market data',
            );
          }

          return Column(
            children: [
              // Column header row.
              _MarketHeader(state: state),
              Expanded(
                child: ListView.builder(
                  itemCount: AppConstants.stockSymbols.length,
                  itemBuilder: (context, index) {
                    final symbol = AppConstants.stockSymbols[index];
                    final price = state.getPrice(symbol);
                    final open = state.getOpenPrice(symbol);
                    final isUpdated = _lastUpdatedSymbol == symbol;
                    final isUp = isUpdated ? _lastIsUp : (price >= open);

                    return StockTile(
                      key: ValueKey(symbol),
                      symbol: symbol,
                      price: price,
                      openPrice: open,
                      isUpdated: isUpdated,
                      isUp: isUp,
                      onTap: () => _openOrderTicket(context, symbol, price),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Navigates to [OrderPage] pre-filled with [symbol] and the current [ltp].
  void _openOrderTicket(BuildContext context, String symbol, double ltp) {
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

/// Column labels above the stock list.
class _MarketHeader extends StatelessWidget {
  final MarketLoaded state;
  const _MarketHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.surfaceVariant,
      child: const Row(
        children: [
          Text('SYMBOL',
              style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                  letterSpacing: 1)),
          Spacer(),
          Text('LTP',
              style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                  letterSpacing: 1)),
          SizedBox(width: 60),
          Text('CHANGE',
              style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                  letterSpacing: 1)),
        ],
      ),
    );
  }
}

/// App bar button showing the current tick interval.
/// Tapping it opens [_TickRateDialog].
class _TickRateButton extends StatelessWidget {
  final int tickIntervalMs;
  const _TickRateButton({required this.tickIntervalMs});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showTickRateDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.speed, size: 14, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              '${tickIntervalMs}ms',
              style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _showTickRateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _TickRateDialog(currentMs: tickIntervalMs),
    );
  }
}

/// Dialog for selecting or fine-tuning the mock feed tick interval.
///
/// Offers four preset buttons and a continuous slider for custom values.
class _TickRateDialog extends StatefulWidget {
  final int currentMs;
  const _TickRateDialog({required this.currentMs});

  @override
  State<_TickRateDialog> createState() => _TickRateDialogState();
}

class _TickRateDialogState extends State<_TickRateDialog> {
  late double _sliderValue;

  /// Named tick-rate presets.
  static const List<_TickOption> _options = [
    _TickOption(label: 'Slow (2s)', ms: 2000),
    _TickOption(label: 'Normal (500ms)', ms: 500),
    _TickOption(label: 'Fast (200ms)', ms: 200),
    _TickOption(label: 'Stress (100ms)', ms: 100),
  ];

  @override
  void initState() {
    super.initState();
    _sliderValue = widget.currentMs.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tick Rate'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Current: ${_sliderValue.round()}ms per tick cycle',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          // Preset buttons.
          ..._options.map((opt) => ListTile(
                title: Text(opt.label),
                dense: true,
                trailing: _sliderValue.round() == opt.ms
                    ? const Icon(Icons.check,
                        color: AppColors.primary, size: 18)
                    : null,
                onTap: () => setState(() => _sliderValue = opt.ms.toDouble()),
              )),
          const SizedBox(height: 8),
          // Fine-grained slider.
          Slider(
            value: _sliderValue.clamp(100, 2000),
            min: 100,
            max: 2000,
            divisions: 38,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _sliderValue = v),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            context
                .read<MarketBloc>()
                .add(MarketTickRateChanged(_sliderValue.round()));
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

/// Immutable preset option used by [_TickRateDialog].
class _TickOption {
  final String label;
  final int ms;
  const _TickOption({required this.label, required this.ms});
}
