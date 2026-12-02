import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Wraps a price-displaying widget and briefly flashes the background whenever
/// [price] changes.
///
/// The flash colour is [AppColors.gainFlash] for an upward move and
/// [AppColors.lossFlash] for a downward move, fading out over [flashDuration].
class PriceFlashCell extends StatefulWidget {
  /// The current price value. A change triggers the flash animation.
  final double price;

  /// True when the last price move was upward; determines flash colour.
  final bool isUp;

  /// The widget whose background flashes on price change.
  final Widget child;

  /// How long the flash background takes to fade to transparent.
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

  /// Tracks the last seen price so we only flash on actual changes.
  double? _lastPrice;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: widget.flashDuration);
    // Start with a transparent animation so the first build shows no flash.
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
      // Pick the direction-appropriate colour and fade it out.
      final flashColor =
          widget.isUp ? AppColors.gainFlash : AppColors.lossFlash;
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
      // Pass child through so Flutter does not rebuild it on each animation frame.
      child: widget.child,
    );
  }
}
