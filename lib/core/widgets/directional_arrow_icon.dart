import 'package:flutter/material.dart';
import 'package:tulip/core/widgets/app_icon.dart';

bool _isRtl(BuildContext context) {
  return Directionality.of(context) == TextDirection.rtl;
}

class DirectionalBackIcon extends StatelessWidget {
  final Color? color;
  final double? size;
  final bool ios;

  const DirectionalBackIcon({
    super.key,
    this.color,
    this.size,
    this.ios = false,
  });

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..scale(_isRtl(context) ? 1.0 : -1.0, 1.0),
      child: AppIcon(AppIconName.back, color: color, size: size ?? 20),
    );
  }
}

class DirectionalNextIcon extends StatelessWidget {
  final Color? color;
  final double? size;

  const DirectionalNextIcon({super.key, this.color, this.size});

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..scale(_isRtl(context) ? 1.0 : -1.0, 1.0),
      child: AppIcon(AppIconName.arrow, color: color, size: size ?? 16),
    );
  }
}
