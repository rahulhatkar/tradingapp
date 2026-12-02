import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../common/change_badge.dart';
import '../common/price_flash_cell.dart';

/// A single row in the Market screen showing one stock's live price and change.
///
/// The row flashes when [isUpdated] is true (i.e. this symbol was the last tick)
/// and delegates the actual flash animation to [PriceFlashCell].
class StockTile extends StatelessWidget {
  /// Stock symbol displayed in the leading column.
  final String symbol;

  /// Current latest traded price.
  final double price;

  /// Session-open price used to compute intraday change.
  final double openPrice;

  /// True when this symbol triggered the most recent market tick.
  final bool isUpdated;

  /// True when the last price move was upward.
  final bool isUp;

  /// Called when the user taps the tile (opens the order ticket).
  final VoidCallback? onTap;

  const StockTile({
    super.key,
    required this.symbol,
    required this.price,
    required this.openPrice,
    required this.isUpdated,
    required this.isUp,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final change = price - openPrice;
    final changePercent = openPrice != 0 ? (change / openPrice) * 100 : 0.0;

    return PriceFlashCell(
      price: price,
      isUp: isUp,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              // Symbol column
              Expanded(
                flex: 3,
                child: Text(
                  symbol,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              // LTP column
              Expanded(
                flex: 3,
                child: Text(
                  formatPrice(price),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Change column
              SizedBox(
                width: 80,
                child: ChangeBadge(
                  change: change,
                  changePercent: changePercent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
