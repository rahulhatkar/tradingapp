import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../../../domain/entities/order.dart';
import '../../blocs/holdings/holdings_bloc.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/order/order_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import 'order_confirmation_page.dart';

/// Buy/Sell order ticket for a single stock.
///
/// Pre-filled with [symbol], [initialSide], [initialLtp], [walletBalance],
/// and [heldQuantity]. While open, the form keeps three values live:
/// - LTP via [MarketBloc] stream
/// - Wallet balance via [WalletBloc] stream
/// - Held quantity via [HoldingsBloc] stream
///
/// All three are forwarded to [OrderBloc] so validation always uses
/// the most current figures.
class OrderPage extends StatefulWidget {
  /// Stock this ticket is for.
  final String symbol;

  /// Pre-selected order direction.
  final OrderSide initialSide;

  /// LTP at the moment the ticket was opened.
  final double initialLtp;

  /// Wallet balance at the moment the ticket was opened.
  final double walletBalance;

  /// Shares held for [symbol] at the moment the ticket was opened.
  final int heldQuantity;

  const OrderPage({
    super.key,
    required this.symbol,
    required this.initialSide,
    required this.initialLtp,
    required this.walletBalance,
    required this.heldQuantity,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _quantityController = TextEditingController();
  StreamSubscription<MarketState>? _marketSub;
  StreamSubscription<WalletState>? _walletSub;
  StreamSubscription<HoldingsState>? _holdingsSub;

  @override
  void initState() {
    super.initState();
    // Initialise the order form with pre-filled values.
    context.read<OrderBloc>().add(OrderFormOpened(
          symbol: widget.symbol,
          side: widget.initialSide,
          ltp: widget.initialLtp,
          walletBalance: widget.walletBalance,
          heldQuantity: widget.heldQuantity,
        ));

    // Keep LTP live while the form is open.
    _marketSub = context.read<MarketBloc>().stream.listen((state) {
      if (!mounted) return;
      if (state is MarketLoaded && state.lastTick?.symbol == widget.symbol) {
        context.read<OrderBloc>().add(OrderPriceUpdated(state.lastTick!.price));
      }
    });

    // Keep wallet balance live so buy validation stays accurate.
    _walletSub = context.read<WalletBloc>().stream.listen((state) {
      if (!mounted) return;
      if (state is WalletLoaded) {
        context.read<OrderBloc>().add(OrderBalanceUpdated(state.balance));
      }
    });

    // Keep held quantity live so sell validation stays accurate.
    _holdingsSub = context.read<HoldingsBloc>().stream.listen((state) {
      if (!mounted) return;
      if (state is HoldingsLoaded) {
        final qty = state.holdings
            .where((h) => h.symbol == widget.symbol)
            .fold(0, (_, h) => h.quantity);
        context.read<OrderBloc>().add(OrderHeldQuantityUpdated(qty));
      }
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _marketSub?.cancel();
    _walletSub?.cancel();
    _holdingsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (prev, curr) => curr is OrderSuccess || curr is OrderFailure,
      listener: (context, state) {
        if (state is OrderSuccess) {
          // Push updated wallet and holdings into their blocs.
          context.read<WalletBloc>().add(WalletUpdated(state.newBalance));
          context.read<HoldingsBloc>().add(HoldingsUpdated(
                holdings: state.updatedHoldings,
                prices:
                    (context.read<MarketBloc>().state as MarketLoaded).prices,
              ));

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => OrderConfirmationPage(order: state.order),
            ),
          );
        } else if (state is OrderFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(state.message), backgroundColor: AppColors.loss),
          );
        }
      },
      builder: (context, state) {
        if (state is! OrderFormState) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        return _buildForm(context, state);
      },
    );
  }

  /// Renders the full order form for the given [state].
  Widget _buildForm(BuildContext context, OrderFormState state) {
    final isBuy = state.side == OrderSide.buy;

    return Scaffold(
      appBar: AppBar(
        title: Text('${state.symbol} Order'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            context.read<OrderBloc>().add(const OrderReset());
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stock info card with live LTP.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      state.symbol,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatPrice(state.ltp),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Text(
                        'LTP (live)',
                        style: TextStyle(
                            color: AppColors.textTertiary, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Available balance row.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Available Balance',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                Text(
                  formatAmount(state.walletBalance),
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),

            // Held quantity row — only relevant when selling.
            if (state.side == OrderSide.sell) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Held Quantity',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  Text(
                    '${state.heldQuantity} shares',
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),

            // Buy / Sell direction toggle.
            const Text('Order Type',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SideButton(
                      label: 'BUY',
                      selected: isBuy,
                      color: AppColors.gain,
                      onTap: () => context
                          .read<OrderBloc>()
                          .add(const OrderSideChanged(OrderSide.buy)),
                    ),
                  ),
                  Expanded(
                    child: _SideButton(
                      label: 'SELL',
                      selected: !isBuy,
                      color: AppColors.loss,
                      onTap: () => context
                          .read<OrderBloc>()
                          .add(const OrderSideChanged(OrderSide.sell)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Quantity input — integers only.
            const Text('Quantity',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) =>
                  context.read<OrderBloc>().add(OrderQuantityChanged(v)),
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 18),
              decoration: InputDecoration(
                hintText: 'Enter quantity',
                errorText: state.error,
                suffixText: 'shares',
                suffixStyle: const TextStyle(color: AppColors.textTertiary),
              ),
            ),

            const SizedBox(height: 20),

            // Order value preview panel.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _SummaryRow(
                    label: 'Price per Share',
                    value: formatPrice(state.ltp),
                  ),
                  const Divider(height: 16),
                  _SummaryRow(
                    label: 'Quantity',
                    value: state.quantity?.toString() ?? '-',
                  ),
                  const Divider(height: 16),
                  _SummaryRow(
                    label: 'Estimated Value',
                    value: state.quantity != null
                        ? formatAmount(state.orderValue)
                        : '-',
                    valueStyle: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Submit button — coloured by order direction.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isBuy ? AppColors.gain : AppColors.loss,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                ),
                onPressed: state.canSubmit
                    ? () =>
                        context.read<OrderBloc>().add(const OrderSubmitted())
                    : null,
                child: Text(
                  isBuy ? 'BUY ${state.symbol}' : 'SELL ${state.symbol}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated Buy/Sell toggle button.
class _SideButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _SideButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: selected ? Border.all(color: color, width: 1.5) : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? color : AppColors.textTertiary,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

/// A labelled key-value row used inside the order value preview panel.
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const _SummaryRow(
      {required this.label, required this.value, this.valueStyle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(
          value,
          style: valueStyle ??
              const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
