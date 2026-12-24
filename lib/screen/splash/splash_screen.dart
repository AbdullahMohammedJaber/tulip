import 'dart:async';

import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_logo.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/utils/services/const.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:tulip/utils/theme/font_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) {
        // Unauthenticated users enter guest mode directly; login is
        // offered later when they reach a feature that requires auth.
        ToRemoveAll(AppRoutes.root);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    hi = MediaQuery.of(context).size.height;
    wi = MediaQuery.of(context).size.width;
    final size = MediaQuery.of(context).size;
    final logoSize = (size.shortestSide * .3).clamp(96.0, 132.0);
    final appName = AppStorage.appName ?? context.tr('app_name');
    final onBrand = ColorManager.onPrimary;
    final reduceMotion = AppDesign.reduceMotion(context);

    Widget logo = Container(
      width: logoSize,
      height: logoSize,
      padding: EdgeInsets.all(logoSize * .17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(logoSize * .3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .22),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Hero(tag: 'app-logo', child: AppLogo(size: logoSize * .66)),
    );

    Widget title = Text(
      appName,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: FontConstants.fontFamily,
        fontSize: FontSize.s28,
        fontWeight: FontWeightManager.extraBold,
        color: onBrand,
      ),
    );

    if (!reduceMotion) {
      logo = logo
          .animate()
          .scaleXY(
            begin: .4,
            end: 1,
            duration: 750.ms,
            curve: Curves.elasticOut,
          )
          .fadeIn(duration: 300.ms);
      title = title
          .animate(delay: 350.ms)
          .fadeIn(duration: 450.ms)
          .slideY(begin: .6, end: 0, duration: 550.ms, curve: AppDesign.curve);
    }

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
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: logoSize * 2,
                              height: logoSize * 2,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (!reduceMotion) ...[
                                    _PulseRing(size: logoSize, delay: 0),
                                    _PulseRing(size: logoSize, delay: 700),
                                  ],
                                  logo,
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDesign.space32,
                              ),
                              child: title,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppDesign.space32),
                      child: SizedBox(
                        width: 110,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            color: Colors.white,
                            backgroundColor: Colors.white.withValues(
                              alpha: .22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Expanding, fading ring behind the logo.
class _PulseRing extends StatelessWidget {
  final double size;
  final int delay;

  const _PulseRing({required this.size, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * .3),
            border: Border.all(
              color: Colors.white.withValues(alpha: .55),
              width: 2,
            ),
          ),
        )
        .animate(
          delay: Duration(milliseconds: delay + 500),
          onPlay: (controller) => controller.repeat(),
        )
        .scaleXY(begin: 1, end: 1.9, duration: 1400.ms, curve: Curves.easeOut)
        .fadeOut(duration: 1400.ms, curve: Curves.easeOut);
  }
}
