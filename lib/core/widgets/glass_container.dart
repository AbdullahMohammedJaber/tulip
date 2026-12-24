import 'dart:ui';

import 'package:tulip/core/widgets/app_design.dart';
import 'package:flutter/material.dart';

/// The app's standard surface: a solid card with a hairline border.
///
/// Pass [frosted] for the few places where content genuinely floats over
/// imagery or scrolling content (bottom bar, actions on product photos); only
/// then is a backdrop blur applied. Cards in lists and grids stay solid, which
/// keeps text contrast high and avoids one blur pass per card.
class GlassContainer extends StatelessWidget {
  final Widget? child;
  final double borderRadius;
  final BorderRadius? borderRadiusOverride;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? fillAlpha;
  final double? borderAlpha;
  final AlignmentGeometry? alignment;
  final double? width;
  final double? height;
  final bool frosted;
  final bool elevated;
  final Color? color;

  const GlassContainer({
    super.key,
    this.child,
    this.borderRadius = AppDesign.radiusLg,
    this.borderRadiusOverride,
    this.blurSigma = AppDesign.blurMd,
    this.padding,
    this.margin,
    this.fillAlpha,
    this.borderAlpha,
    this.alignment,
    this.width,
    this.height,
    this.frosted = false,
    this.elevated = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadiusOverride ?? BorderRadius.circular(borderRadius);
    // Light mode separates cards with a soft lift; dark mode needs a hairline.
    final border =
        AppDesign.isDark(context)
            ? Border.fromBorderSide(
              AppDesign.softBorder(context, alpha: borderAlpha ?? 1),
            )
            : null;

    if (!frosted) {
      return Container(
        margin: margin,
        width: width,
        height: height,
        padding: padding,
        alignment: alignment,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: color ?? AppDesign.surface(context),
          borderRadius: radius,
          border: border,
          boxShadow:
              elevated ? AppDesign.softShadow(context, alpha: .055) : null,
        ),
        child: child,
      );
    }

    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppDesign.glassShadow(context),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            alignment: alignment,
            decoration: BoxDecoration(
              color: color ?? AppDesign.glassFill(context, alpha: fillAlpha),
              borderRadius: radius,
              border: Border.fromBorderSide(
                AppDesign.glassBorder(context, alpha: borderAlpha),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Page background used behind the app shell and full-screen flows. A calm,
/// static scaffold color: no animated blobs competing with product imagery.
class GlassBackground extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;

  const GlassBackground({super.key, required this.child, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }
}
