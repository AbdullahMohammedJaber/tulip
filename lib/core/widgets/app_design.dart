import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';

/// Design tokens shared by every screen ("Vibrant Market" language).
///
/// Shape lock:
/// - [radiusSm] 12: images inside cards, badges, icon tiles
/// - [radiusMd] 16: inputs, chips, small cards
/// - [radiusLg] 22: product / content cards
/// - [radiusXl] 28: sheets, dialogs, hero surfaces, banners
/// - [radiusPill]: every button and the floating nav bar
class AppDesign {
  AppDesign._();

  // Spacing (4/8 rhythm).
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double gutter = 16;

  // Radius.
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;
  static const double radiusPill = 999;
  static const double buttonRadius = radiusPill;
  static const double inputRadius = radiusMd;

  // Sizing.
  static const double controlHeight = 54;
  static const double minTouchTarget = 44;

  // Motion. Exits run faster than entrances; pops use a light overshoot.
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration stagger = Duration(milliseconds: 55);
  static const Curve curve = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) == true;

  /// [duration], or zero when the OS "remove animations" setting is on.
  static Duration motion(BuildContext context, Duration duration) {
    return reduceMotion(context) ? Duration.zero : duration;
  }

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Surfaces & text.
  static Color surface(BuildContext context) => Theme.of(context).cardColor;

  static Color surfaceMuted(BuildContext context) =>
      isDark(context) ? ColorManager.darkSurfaceMuted : ColorManager.boxColor;

  static Color borderColor(BuildContext context) =>
      isDark(context) ? ColorManager.darkBorder : ColorManager.border;

  static Color strongText(BuildContext context) =>
      isDark(context) ? ColorManager.darkText : ColorManager.blackColor;

  /// Secondary text. Both values keep >= 4.5:1 on their surfaces.
  static Color mutedText(BuildContext context) =>
      isDark(context) ? ColorManager.darkTextMuted : ColorManager.textGrey;

  /// Faint brand tint, used for selected rows, chips and highlighted panels.
  static Color softSurface(BuildContext context) {
    return Color.alphaBlend(
      ColorManager.primaryColor.withValues(alpha: isDark(context) ? .16 : .09),
      surface(context),
    );
  }

  /// Brand color for text/icons drawn directly on a surface.
  static Color accentText(BuildContext context) =>
      isDark(context) ? ColorManager.primaryColor : ColorManager.primaryStrong;

  static BorderSide softBorder(BuildContext context, {double alpha = 1}) {
    return BorderSide(color: borderColor(context).withValues(alpha: alpha));
  }

  /// Two-layer shadow: a slate contact shadow plus a faint brand-tinted
  /// ambient one, so cards feel lifted and warm instead of grey.
  static List<BoxShadow> softShadow(
    BuildContext context, {
    double alpha = .07,
  }) {
    if (isDark(context)) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: alpha * 4),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
    }
    return [
      BoxShadow(
        color: const Color(0xff101828).withValues(alpha: alpha),
        blurRadius: 22,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: ColorManager.primaryColor.withValues(alpha: alpha * .7),
        blurRadius: 40,
        spreadRadius: -8,
        offset: const Offset(0, 18),
      ),
    ];
  }

  /// Colored lift under primary CTAs.
  static List<BoxShadow> brandShadow({double alpha = .35}) => [
    BoxShadow(
      color: ColorManager.primaryStrong.withValues(alpha: alpha),
      blurRadius: 22,
      spreadRadius: -6,
      offset: const Offset(0, 12),
    ),
  ];

  static BoxDecoration cardDecoration(BuildContext context) {
    return BoxDecoration(
      color: surface(context),
      borderRadius: BorderRadius.circular(radiusLg),
      border:
          isDark(context) ? Border.fromBorderSide(softBorder(context)) : null,
      boxShadow: softShadow(context, alpha: .05),
    );
  }

  /// Brand gradient fill for hero headers and primary CTAs.
  static LinearGradient brandGradient({
    AlignmentGeometry begin = AlignmentDirectional.topStart,
    AlignmentGeometry end = AlignmentDirectional.bottomEnd,
  }) {
    return LinearGradient(
      begin: begin,
      end: end,
      colors: ColorManager.brandGradient,
    );
  }

  /// One border shape shared by every text field in the app.
  static OutlineInputBorder inputBorder(
    BuildContext context, {
    Color? color,
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(color: color ?? Colors.transparent, width: width),
    );
  }

  /// Filled, borderless-at-rest inputs that light up with the brand color on
  /// focus. All states share [inputRadius].
  static InputDecoration inputDecoration(
    BuildContext context, {
    String? hintText,
    String? labelText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool isDense = false,
    Color? fillColor,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
      vertical: 17,
      horizontal: 18,
    ),
  }) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      isDense: isDense,
      filled: true,
      fillColor: fillColor ?? surfaceMuted(context),
      contentPadding: contentPadding,
      border: inputBorder(context),
      enabledBorder: inputBorder(context),
      disabledBorder: inputBorder(context),
      focusedBorder: inputBorder(
        context,
        color: ColorManager.primaryColor,
        width: 1.8,
      ),
      errorBorder: inputBorder(context, color: errorColor, width: 1.2),
      focusedErrorBorder: inputBorder(context, color: errorColor, width: 1.8),
    );
  }

  // Frosted overlays: only for content floating over imagery or scrolling
  // content (bottom bar, actions on product photos).
  static const double blurSm = 10;
  static const double blurMd = 18;
  static const double blurLg = 26;

  static Color glassFill(BuildContext context, {double? alpha}) {
    return surface(context).withValues(alpha: alpha ?? .82);
  }

  static BorderSide glassBorder(BuildContext context, {double? alpha}) {
    return BorderSide(
      color: (isDark(context) ? Colors.white : Colors.white).withValues(
        alpha: alpha ?? (isDark(context) ? .10 : .65),
      ),
    );
  }

  static List<BoxShadow> glassShadow(BuildContext context) =>
      softShadow(context, alpha: .10);

  static BoxDecoration glassDecoration(
    BuildContext context, {
    double radius = radiusLg,
    double? fillAlpha,
    double? borderAlpha,
  }) {
    return BoxDecoration(
      color: glassFill(context, alpha: fillAlpha),
      borderRadius: BorderRadius.circular(radius),
      border: Border.fromBorderSide(glassBorder(context, alpha: borderAlpha)),
      boxShadow: glassShadow(context),
    );
  }
}
