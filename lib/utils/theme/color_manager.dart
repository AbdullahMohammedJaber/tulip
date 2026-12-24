import 'package:flutter/material.dart';

/// Raw color tokens. One cool-neutral (slate) family for every gray in the
/// app, plus a single brand accent that the store can rebrand at runtime via
/// [applyBrandColors]. Widgets should prefer the context-aware helpers in
/// `AppDesign` (which switch per light/dark theme) over these raw values.
class ColorManager {
  ColorManager._();

  // Brand (rebrandable from SystemSettings).
  static Color primaryColor = const Color(0xffFF7417);
  static Color primaryDarkColor = const Color(0xffE5620A);
  static Color secondaryColor = const Color(0xffFF7417);
  static Color accentColor = const Color(0xffFF7417);

  // Neutrals: light theme.
  static Color whiteColor = const Color(0xffFFFFFF);
  static Color blackColor = const Color(0xff14171F);
  static Color greyColor = const Color(0xff5B6170);
  static Color textGrey = const Color(0xff5B6170);
  static Color textHint = const Color(0xff6B7180);
  static Color border = const Color(0xffE4E7EC);
  static Color backgroundColor = const Color(0xffF6F7F9);
  static Color borderBlue = const Color(0xffE4E7EC);
  static Color boxColor = const Color(0xffF0F2F5);

  // Neutrals: dark theme.
  static const Color darkBackground = Color(0xff0E1116);
  static const Color darkSurface = Color(0xff171B22);
  static const Color darkSurfaceMuted = Color(0xff1F242D);
  static const Color darkBorder = Color(0xff2A303A);
  static const Color darkText = Color(0xffF2F4F7);
  static const Color darkTextMuted = Color(0xffA3AAB8);

  // Semantic colors.
  static Color successColor = const Color(0xff12805C);
  static Color successBackground = const Color(0xffECFDF3);
  static Color successBorder = const Color(0xffABEFC6);
  static Color errorColor = const Color(0xffD92D20);
  static Color errorBackground = const Color(0xffFEF3F2);
  static Color errorBorder = const Color(0xffFECDCA);
  static Color ratingStarColor = const Color(0xffF5A524);
  static Color discountBadgeColor = const Color(0xffD92D20);

  /// Deeper shade of the brand used for every *filled* brand surface that
  /// carries text (buttons, hero header, active nav pill). It is derived from
  /// the server-driven [primaryColor] by lowering lightness until white text
  /// reaches WCAG AA (4.5:1), so it stays on-brand for any store color.
  static Color get primaryStrong {
    if (_strongSource != primaryColor || _strongCache == null) {
      _strongSource = primaryColor;
      var hsl = HSLColor.fromColor(primaryColor);
      var color = primaryColor;
      while (_contrast(whiteColor, color) < 4.5 && hsl.lightness > .05) {
        hsl = hsl.withLightness((hsl.lightness - .02).clamp(0.0, 1.0));
        color = hsl.toColor();
      }
      _strongCache = color;
    }
    return _strongCache!;
  }

  static Color? _strongCache;
  static Color? _strongSource;

  /// Two-stop brand gradient for hero surfaces. Both stops keep white text
  /// readable.
  static List<Color> get brandGradient {
    final strong = HSLColor.fromColor(primaryStrong);
    return [
      strong.withLightness((strong.lightness + .03).clamp(0.0, 1.0)).toColor(),
      strong.withLightness((strong.lightness - .10).clamp(0.0, 1.0)).toColor(),
    ];
  }

  /// Foreground for text/icons on a [primaryStrong] fill (white in practice).
  static Color get onPrimary => onColor(primaryStrong);

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final hi = la > lb ? la : lb;
    final lo = la > lb ? lb : la;
    return (hi + .05) / (lo + .05);
  }

  static Color onColor(Color background) {
    final luminance = background.computeLuminance();
    final whiteContrast = 1.05 / (luminance + .05);
    final darkContrast =
        (luminance + .05) / (blackColor.computeLuminance() + .05);
    return whiteContrast >= darkContrast ? whiteColor : blackColor;
  }

  static void applyBrandColors({
    String? primary,
    String? secondary,
    String? accent,
  }) {
    primaryColor = _colorFromHex(primary) ?? primaryColor;
    secondaryColor = _colorFromHex(secondary) ?? primaryColor;
    accentColor = _colorFromHex(accent) ?? secondaryColor;
    primaryDarkColor = _darken(primaryColor);
  }

  static Color? _colorFromHex(String? value) {
    final hex = value?.trim().replaceFirst('#', '');
    if (hex == null || hex.isEmpty) return null;

    final normalized = hex.length == 6 ? 'FF$hex' : hex;
    if (normalized.length != 8) return null;

    final colorValue = int.tryParse(normalized, radix: 16);
    return colorValue == null ? null : Color(colorValue);
  }

  static Color _darken(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - .08).clamp(0.0, 1.0)).toColor();
  }
}
