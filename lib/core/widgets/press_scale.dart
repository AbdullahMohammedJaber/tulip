import 'package:tulip/core/widgets/app_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Wraps [child] with a tactile tap-down/tap-up scale animation, then
/// invokes [onTap]. Purely a visual affordance — the tap itself still
/// fires [onTap] exactly like a plain `GestureDetector`.
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleTo;

  const PressScale({
    super.key,
    required this.child,
    required this.onTap,
    this.scaleTo = .97,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
      onTap: widget.onTap,
      child: widget.child
          .animate(target: _pressed ? 1 : 0)
          .scale(
            end: Offset(widget.scaleTo, widget.scaleTo),
            duration: AppDesign.motion(context, AppDesign.fast),
            curve: Curves.easeOutCubic,
          ),
    );
  }
}
