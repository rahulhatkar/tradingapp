import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Wraps a price-displaying widget and flashes the background on price change.
class PriceFlashCell extends StatefulWidget {
  final double price;
  final bool isUp;
  final Widget child;
  final Duration flashDuration;

  const PriceFlashCell({
    super.key,
    required this.price,
    required this.isUp,
    required this.child,
    this.flashDuration = const Duration(milliseconds: 400),
  });

  @override
  State<PriceFlashCell> createState() => _PriceFlashCellState();
}

class _PriceFlashCellState extends State<PriceFlashCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  double? _lastPrice;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.flashDuration);
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_controller);
    _lastPrice = widget.price;
  }

  @override
  void didUpdateWidget(PriceFlashCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.price != _lastPrice) {
      _lastPrice = widget.price;
      final flashColor = widget.isUp ? AppColors.gainFlash : AppColors.lossFlash;
      _colorAnimation = ColorTween(
        begin: flashColor,
        end: Colors.transparent,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          color: _colorAnimation.value,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
