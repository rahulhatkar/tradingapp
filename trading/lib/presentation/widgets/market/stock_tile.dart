import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';
import '../common/price_flash_cell.dart';
import '../common/change_badge.dart';

class StockTile extends StatelessWidget {
  final String symbol;
  final double price;
  final double openPrice;
  final bool isUpdated;
  final bool isUp;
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
              // Symbol & name placeholder
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      symbol,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NSE',
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              // LTP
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
              // Change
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
