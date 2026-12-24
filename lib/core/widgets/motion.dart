import 'dart:math' as math;

import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Motion building blocks for the storefront. Every widget here renders its
/// final, static state when the OS "remove animations" setting is on.

/// Entrance: fade + rise + slight scale, staggered by [index].
class Reveal extends StatelessWidget {
  final Widget child;
  final int index;
  final double rise;
  final Axis axis;

  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.rise = .14,
    this.axis = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    if (AppDesign.reduceMotion(context)) return child;
    final delay = AppDesign.stagger * index.clamp(0, 10);
    final animated = child
        .animate(delay: delay)
        .fadeIn(duration: AppDesign.slow, curve: AppDesign.curve)
        .scaleXY(
          begin: .96,
          end: 1,
          duration: AppDesign.slow,
          curve: AppDesign.curve,
        );
    return axis == Axis.vertical
        ? animated.slideY(
          begin: rise,
          end: 0,
          duration: AppDesign.slow,
          curve: AppDesign.curve,
        )
        : animated.slideX(
          begin: rise,
          end: 0,
          duration: AppDesign.slow,
          curve: AppDesign.curve,
        );
  }
}

/// Gentle endless float, for empty-state illustrations and hero badges.
class FloatingBob extends StatelessWidget {
  final Widget child;
  final double distance;
  final Duration period;

  const FloatingBob({
    super.key,
    required this.child,
    this.distance = 6,
    this.period = const Duration(milliseconds: 2400),
  });

  @override
  Widget build(BuildContext context) {
    if (AppDesign.reduceMotion(context)) return child;
    return child
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(
          begin: -distance / 2,
          end: distance / 2,
          duration: period,
          curve: Curves.easeInOutSine,
        );
  }
}

/// Periodic light sweep across a CTA to draw the eye without looping
/// constantly (one pass, then a pause).
class ShineSweep extends StatelessWidget {
  final Widget child;
  final Duration pause;

  const ShineSweep({
    super.key,
    required this.child,
    this.pause = const Duration(milliseconds: 2600),
  });

  @override
  Widget build(BuildContext context) {
    if (AppDesign.reduceMotion(context)) return child;
    return child
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(
          delay: pause,
          duration: const Duration(milliseconds: 1100),
          color: Colors.white.withValues(alpha: .38),
          angle: math.pi / 5,
        );
  }
}

/// Small count bubble that pops whenever [count] changes.
class CountBadge extends StatelessWidget {
  final int count;
  final Color? color;
  final Color? textColor;

  const CountBadge({
    super.key,
    required this.count,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      key: ValueKey(count),
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color ?? ColorManager.errorColor,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppDesign.surface(context), width: 2),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: textColor ?? Colors.white,
          fontSize: 10.5,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return AnimatedSwitcher(
      duration: AppDesign.motion(context, AppDesign.slow),
      switchInCurve: Curves.elasticOut,
      transitionBuilder:
          (child, animation) => ScaleTransition(scale: animation, child: child),
      child: count <= 0 ? const SizedBox.shrink(key: ValueKey(0)) : badge,
    );
  }
}

/// Number that rolls smoothly to its new value (prices, totals).
class AnimatedNumber extends StatelessWidget {
  final double value;
  final String Function(double value) format;
  final TextStyle style;

  const AnimatedNumber({
    super.key,
    required this.value,
    required this.format,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: AppDesign.motion(context, AppDesign.slow),
      curve: AppDesign.curve,
      builder:
          (context, animated, _) => Text(
            format(animated),
            style: style.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
    );
  }
}

/// Wraps an icon and plays a ring + particle burst when [active] flips to
/// true (e.g. adding to favorites).
class BurstOnActivate extends StatefulWidget {
  final bool active;
  final Widget child;
  final Color color;
  final double size;

  const BurstOnActivate({
    super.key,
    required this.active,
    required this.child,
    required this.color,
    this.size = 44,
  });

  @override
  State<BurstOnActivate> createState() => _BurstOnActivateState();
}

class _BurstOnActivateState extends State<BurstOnActivate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(covariant BurstOnActivate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active &&
        !oldWidget.active &&
        !AppDesign.reduceMotion(context)) {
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
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder:
                    (context, _) => CustomPaint(
                      painter: _BurstPainter(
                        progress: _controller.value,
                        color: widget.color,
                      ),
                    ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              // Squash then overshoot.
              final scale =
                  t == 0 ? 1.0 : 1 + math.sin(t * math.pi) * .35 * (1 - t * .6);
              return Transform.scale(scale: scale, child: child);
            },
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double progress;
  final Color color;

  _BurstPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0 || progress == 1) return;
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2;

    // Expanding ring.
    final ringT = Curves.easeOut.transform((progress * 1.6).clamp(0, 1));
    canvas.drawCircle(
      center,
      base * (.4 + ringT * .9),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1 - ringT)
        ..color = color.withValues(alpha: (1 - ringT) * .8),
    );

    // Particles.
    final pT = Curves.easeOutCubic.transform(progress);
    final particle = Paint()..color = color.withValues(alpha: 1 - progress);
    for (var i = 0; i < 8; i++) {
      final angle = (i / 8) * math.pi * 2 + .3;
      final distance = base * (.55 + pT * .85);
      final offset = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance,
      );
      canvas.drawCircle(
        offset,
        (i.isEven ? 2.6 : 1.8) * (1 - progress * .7),
        particle,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Soft, slowly drifting light orbs for gradient hero surfaces. Paints
/// inside its own repaint boundary so the rest of the tree stays still.
class HeroOrbs extends StatefulWidget {
  final double intensity;

  const HeroOrbs({super.key, this.intensity = 1});

  @override
  State<HeroOrbs> createState() => _HeroOrbsState();
}

class _HeroOrbsState extends State<HeroOrbs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppDesign.reduceMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder:
              (context, _) => CustomPaint(
                painter: _OrbsPainter(
                  t: _controller.value * math.pi * 2,
                  glow: ColorManager.primaryColor,
                  intensity: widget.intensity,
                ),
              ),
        ),
      ),
    );
  }
}

class _OrbsPainter extends CustomPainter {
  final double t;
  final Color glow;
  final double intensity;

  _OrbsPainter({required this.t, required this.glow, required this.intensity});

  void _orb(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _orb(
      canvas,
      Offset(w * .85 + math.cos(t) * 18, h * .1 + math.sin(t) * 14),
      w * .45,
      glow.withValues(alpha: .55 * intensity),
    );
    _orb(
      canvas,
      Offset(w * .1 + math.sin(t) * 20, h * .9 + math.cos(t) * 12),
      w * .38,
      Colors.white.withValues(alpha: .10 * intensity),
    );
    // Thin decorative ring.
    canvas.drawCircle(
      Offset(w * .78 + math.sin(t) * 8, h * .55),
      w * .22,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: .10 * intensity),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbsPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.glow != glow;
}
