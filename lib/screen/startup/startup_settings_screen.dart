import 'dart:async';
import 'dart:math' as math;

import 'package:tulip/controller/app_settings_cubit.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/utils/fcm/fcm.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StartupSettingsScreen extends StatefulWidget {
  const StartupSettingsScreen({super.key});

  @override
  State<StartupSettingsScreen> createState() => _StartupSettingsScreenState();
}

class _StartupSettingsScreenState extends State<StartupSettingsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;
  late final Animation<double> _turn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: .97, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    _turn = Tween<double>(
      begin: 0,
      end: math.pi * 2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSettings());
  }

  Future<void> _loadSettings() async {
    final minimumAnimation = Future<void>.delayed(
      const Duration(milliseconds: 1800),
    );
    await Future.wait([
      context.read<AppSettingsCubit>().loadRemoteSettings(),
      minimumAnimation,
      // Keep the user on this screen until they've accepted or rejected the
      // notification permission prompt, instead of racing past it.
      NotificationService().requestNotificationPermissionIfNeeded(),
    ]);

    if (mounted) {
      ToRemoveAll(AppRoutes.splash);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: AppDesign.brandGradient()),
          child: Stack(
            children: [
              const Positioned.fill(child: HeroOrbs(intensity: 1.3)),
              SafeArea(
                child: Center(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulse.value,
                        child: CustomPaint(
                          size: const Size.square(96),
                          painter: _SettingsLoaderPainter(
                            progress: _turn.value,
                            color: Colors.white,
                            isDark: true,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsLoaderPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isDark;

  const _SettingsLoaderPainter({
    required this.progress,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final basePaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: isDark ? .18 : .12);
    final arcPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..color = color;
    final dotPaint =
        Paint()
          ..style = PaintingStyle.fill
          ..color = color.withValues(alpha: .82);

    canvas.drawCircle(center, radius - 5, basePaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 5),
      progress,
      math.pi * 1.35,
      false,
      arcPaint,
    );

    for (var i = 0; i < 3; i++) {
      final angle = progress + (i * math.pi * 2 / 3);
      final dotCenter = Offset(
        center.dx + math.cos(angle) * (radius - 26),
        center.dy + math.sin(angle) * (radius - 26),
      );
      canvas.drawCircle(dotCenter, 7 - i.toDouble(), dotPaint);
    }

    canvas.drawCircle(
      center,
      18 + (math.sin(progress) + 1) * 5,
      Paint()
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: .12),
    );
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..style = PaintingStyle.fill
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _SettingsLoaderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.isDark != isDark;
  }
}
