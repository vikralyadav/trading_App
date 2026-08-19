import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../constants/app_constants.dart';
import '../money/money.dart';

/// Tints its child green or red for a moment whenever [value] changes.
///
/// The tint is driven by an `AnimationController` rather than by rebuilding, so
/// the fade runs on the compositor side of the widget tree: the child is passed
/// through `AnimatedBuilder`'s `child` slot and is never rebuilt during the
/// animation.
class PriceFlash extends StatefulWidget {
  const PriceFlash({
    super.key,
    required this.value,
    required this.child,
    this.borderRadius = 6,
    this.intensity = 64,
  });

  final Money value;
  final Widget child;
  final double borderRadius;

  /// Peak alpha of the tint, 0–255.
  final int intensity;

  @override
  State<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends State<PriceFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppConstants.flashDuration,
  );

  Color _flashColor = AppColors.up;

  @override
  void didUpdateWidget(covariant PriceFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;
    _flashColor =
        widget.value > oldWidget.value ? AppColors.up : AppColors.down;
    _controller
      ..value = 1
      ..animateTo(0, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final int alpha = (_controller.value * widget.intensity).round();
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _flashColor.withAlpha(alpha),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
          child: child,
        );
      },
    );
  }
}
