import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../../../domain/entities/order.dart';
import '../../blocs/wallet/wallet_bloc.dart';

/// Full-screen confirmation shown after a successful order execution.
///
/// Displays the executed order details (symbol, side, qty, price, total)
/// and the updated wallet balance. The user can either return to the app
/// root or go back to place another order.
class OrderConfirmationPage extends StatelessWidget {
  final Order order;

  const OrderConfirmationPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? AppColors.gain : AppColors.loss;
    final sideLabel = isBuy ? 'BUY' : 'SELL';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Order Confirmed'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 32),
            // Direction-coloured success icon.
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: sideColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline,
                color: sideColor,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Order Executed',
              style: TextStyle(
                color: sideColor,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            // Execution timestamp.
            Text(
              '${order.timestamp.day}/${order.timestamp.month}/${order.timestamp.year} '
              '${order.timestamp.hour.toString().padLeft(2, '0')}:'
              '${order.timestamp.minute.toString().padLeft(2, '0')}:'
              '${order.timestamp.second.toString().padLeft(2, '0')}',
              style:
                  const TextStyle(color: AppColors.textTertiary, fontSize: 13),
            ),
            const SizedBox(height: 32),
            // Order detail card.
            _OrderDetailCard(
                order: order, sideColor: sideColor, sideLabel: sideLabel),
            const SizedBox(height: 20),
            // Live wallet balance after the order.
            BlocBuilder<WalletBloc, WalletState>(
              builder: (context, state) {
                if (state is WalletLoaded) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Available Balance',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                        ),
                        Text(
                          formatAmount(state.balance),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const Spacer(),
            // Returns to the app shell, discarding the order and ticket routes.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Done'),
              ),
            ),
            const SizedBox(height: 8),
            // Returns to the previous screen to place another order.
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Place Another Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card showing the executed order's symbol, direction badge, quantity,
/// price per share, and total value.
class _OrderDetailCard extends StatelessWidget {
  final Order order;
  final Color sideColor;
  final String sideLabel;

  const _OrderDetailCard({
    required this.order,
    required this.sideColor,
    required this.sideLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          // Symbol row with direction badge.
          Row(
            children: [
              Expanded(
                child: Text(
                  order.symbol,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sideColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: sideColor, width: 0.5),
                ),
                child: Text(
                  sideLabel,
                  style: TextStyle(
                    color: sideColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _Row(label: 'Quantity', value: '${order.quantity} shares'),
          const SizedBox(height: 8),
          _Row(label: 'Price', value: formatPrice(order.price)),
          const Divider(height: 24),
          _Row(
            label: 'Total Value',
            value: formatAmount(order.totalValue),
            valueStyle: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled key-value row used inside [_OrderDetailCard].
class _Row extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const _Row({required this.label, required this.value, this.valueStyle});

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
