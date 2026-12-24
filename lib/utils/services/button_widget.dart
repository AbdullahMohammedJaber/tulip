import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';

import 'defulat_text.dart';

/// Primary pill CTA: brand gradient, colored lift, occasional light sweep.
/// Pass `title: true` to show the loading state (the pill morphs into a
/// circle with a spinner and ignores taps). A custom [colorButton] renders a
/// flat fill instead of the brand gradient.
class ButtonWidget extends StatefulWidget {
  final dynamic title;
  final Color? colorTitle;
  final double? sizeTitle;
  final FontWeight? fontWeight;
  final Color? colorButton;
  final double? heightButton;
  final Function()? onTap;
  final double? radius;
  final Widget? icon;
  final bool shine;

  const ButtonWidget({
    super.key,
    this.title,
    this.colorTitle,
    this.sizeTitle = 16,
    this.radius = AppDesign.buttonRadius,
    this.heightButton = AppDesign.controlHeight,
    this.onTap,
    this.fontWeight,
    this.colorButton,
    this.icon,
    this.shine = false,
  });

  @override
  State<ButtonWidget> createState() => _ButtonWidgetState();
}

class _ButtonWidgetState extends State<ButtonWidget> {
  bool _pressed = false;

  bool get _isLoading => widget.title is bool && widget.title == true;
  bool get _enabled => !_isLoading && widget.onTap != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.heightButton ?? AppDesign.controlHeight;
    final flat = widget.colorButton;
    final disabled = widget.onTap == null && !_isLoading;
    final foreground =
        disabled && flat == null
            ? AppDesign.mutedText(context)
            : widget.colorTitle ??
                (flat != null
                    ? ColorManager.onColor(flat)
                    : ColorManager.onPrimary);
    final duration = AppDesign.motion(context, AppDesign.normal);

    Widget label =
        _isLoading
            ? SizedBox(
              key: const ValueKey('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                color: foreground,
                strokeWidth: 2.6,
                strokeCap: StrokeCap.round,
              ),
            )
            : Padding(
              key: const ValueKey('text'),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    IconTheme(
                      data: IconThemeData(color: foreground, size: 20),
                      child: widget.icon!,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: DefaultText(
                      widget.title?.toString(),
                      fontSize: widget.sizeTitle,
                      fontWeight: widget.fontWeight ?? FontWeight.w800,
                      color: foreground,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );

    return Semantics(
      button: true,
      enabled: _enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _enabled ? widget.onTap : null,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        child: AnimatedScale(
          duration: AppDesign.motion(context, AppDesign.fast),
          curve: AppDesign.curve,
          scale: _pressed ? .96 : 1,
          child: LayoutBuilder(
            builder: (context, constraints) {
              Widget pill = AnimatedContainer(
                duration: duration,
                curve: AppDesign.curve,
                height: height,
                width:
                    _isLoading
                        ? height
                        : constraints.hasBoundedWidth
                        ? constraints.maxWidth
                        : null,
                decoration: BoxDecoration(
                  color:
                      flat?.withValues(alpha: disabled ? .45 : 1) ??
                      (disabled ? AppDesign.surfaceMuted(context) : null),
                  gradient:
                      flat == null && !disabled
                          ? AppDesign.brandGradient()
                          : null,
                  borderRadius: BorderRadius.circular(
                    _isLoading
                        ? height / 2
                        : widget.radius ?? AppDesign.buttonRadius,
                  ),
                  boxShadow:
                      flat == null && !disabled && !_pressed
                          ? AppDesign.brandShadow()
                          : null,
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(duration: duration, child: label),
              );
              if (widget.shine && _enabled) {
                pill = ClipRRect(
                  borderRadius: BorderRadius.circular(
                    widget.radius ?? AppDesign.buttonRadius,
                  ),
                  child: ShineSweep(child: pill),
                );
              }
              // heightFactor keeps the button as tall as the pill; a bare
              // Center would stretch to fill unbounded-ish parents such as
              // a Scaffold's bottomNavigationBar.
              return Center(heightFactor: 1, child: pill);
            },
          ),
        ),
      ),
    );
  }
}

/// Secondary outlined pill, same metrics as [ButtonWidget].
class ButtonWidgetBorder extends StatefulWidget {
  final dynamic title;
  final Color? colorTitle;
  final double? sizeTitle;
  final FontWeight? fontWeight;
  final Color? colorButton;
  final double? heightButton;
  final Function()? onTap;
  final double? radius;

  const ButtonWidgetBorder({
    super.key,
    this.title,
    this.colorTitle,
    this.sizeTitle = 16,
    this.radius = AppDesign.buttonRadius,
    this.heightButton = AppDesign.controlHeight,
    this.onTap,
    this.fontWeight,
    this.colorButton,
  });

  @override
  State<ButtonWidgetBorder> createState() => _ButtonWidgetBorderState();
}

class _ButtonWidgetBorderState extends State<ButtonWidgetBorder> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = widget.title is bool && widget.title == true;
    final borderColor = widget.colorButton ?? AppDesign.borderColor(context);
    final foreground = widget.colorTitle ?? AppDesign.strongText(context);
    final enabled = widget.onTap != null && !isLoading;

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? widget.onTap : null,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: AnimatedScale(
          scale: _pressed ? .96 : 1,
          duration: AppDesign.motion(context, AppDesign.fast),
          child: AnimatedContainer(
            duration: AppDesign.motion(context, AppDesign.fast),
            height: widget.heightButton,
            decoration: BoxDecoration(
              color:
                  _pressed
                      ? AppDesign.surfaceMuted(context)
                      : AppDesign.surface(context),
              borderRadius: BorderRadius.circular(
                widget.radius ?? AppDesign.buttonRadius,
              ),
              border: Border.all(color: borderColor, width: 1.4),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child:
                isLoading
                    ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: foreground,
                        strokeWidth: 2.4,
                        strokeCap: StrokeCap.round,
                      ),
                    )
                    : DefaultText(
                      widget.title?.toString(),
                      fontSize: widget.sizeTitle,
                      fontWeight: widget.fontWeight ?? FontWeight.w700,
                      color: foreground,
                      textAlign: TextAlign.center,
                    ),
          ),
        ),
      ),
    );
  }
}
