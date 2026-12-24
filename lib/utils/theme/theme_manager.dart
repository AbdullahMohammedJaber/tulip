import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:tulip/utils/theme/font_manager.dart';
import 'package:tulip/utils/theme/styles_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

ThemeData getApplicationTheme() => _buildTheme(Brightness.light);

ThemeData getDarkApplicationTheme() => _buildTheme(Brightness.dark);

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  // Filled controls use the deep brand shade so white labels pass AA; the
  // raw brand color stays the accent for indicators, icons and focus rings.
  final primary =
      isDark ? ColorManager.primaryColor : ColorManager.primaryStrong;
  final onPrimary =
      isDark ? ColorManager.onColor(primary) : ColorManager.onPrimary;

  final background =
      isDark ? ColorManager.darkBackground : ColorManager.backgroundColor;
  final surface = isDark ? ColorManager.darkSurface : ColorManager.whiteColor;
  final surfaceMuted =
      isDark ? ColorManager.darkSurfaceMuted : ColorManager.boxColor;
  final border = isDark ? ColorManager.darkBorder : ColorManager.border;
  final text = isDark ? ColorManager.darkText : ColorManager.blackColor;
  final textMuted = isDark ? ColorManager.darkTextMuted : ColorManager.textGrey;
  final hint = isDark ? ColorManager.darkTextMuted : ColorManager.textHint;
  final error = isDark ? const Color(0xffF97066) : ColorManager.errorColor;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: onPrimary,
    secondary: ColorManager.secondaryColor,
    onSecondary: ColorManager.onColor(ColorManager.secondaryColor),
    error: error,
    onError: ColorManager.whiteColor,
    surface: surface,
    onSurface: text,
    onSurfaceVariant: textMuted,
    surfaceContainerHighest: surfaceMuted,
    surfaceContainerHigh: surfaceMuted,
    surfaceContainer: surfaceMuted,
    surfaceContainerLow: surface,
    surfaceContainerLowest: surface,
    outline: border,
    outlineVariant: border,
    shadow: isDark ? Colors.black : const Color(0xff101828),
    scrim: Colors.black,
    inverseSurface: isDark ? ColorManager.darkText : ColorManager.blackColor,
    onInverseSurface: isDark ? ColorManager.blackColor : ColorManager.darkText,
  );

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
  );
  final buttonText = getSemiBoldStyle(fontSize: FontSize.s15, color: onPrimary);

  OutlineInputBorder inputBorder(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDesign.inputRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  final overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: surface,
    systemNavigationBarIconBrightness:
        isDark ? Brightness.light : Brightness.dark,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    primaryColor: primary,
    primaryColorLight: textMuted,
    primaryColorDark: ColorManager.primaryDarkColor,
    scaffoldBackgroundColor: background,
    canvasColor: background,
    cardColor: surface,
    dividerColor: border,
    disabledColor: isDark ? const Color(0xff5B6170) : const Color(0xffA3AAB8),
    hintColor: hint,
    splashColor: primary.withValues(alpha: .10),
    highlightColor: primary.withValues(alpha: .06),
    splashFactory: InkSparkle.splashFactory,
    fontFamily: FontConstants.fontFamily,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    iconTheme: IconThemeData(color: text, size: 22),
    primaryIconTheme: IconThemeData(color: onPrimary),

    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 0,
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: text,
      iconTheme: IconThemeData(color: text),
      systemOverlayStyle: overlayStyle,
      titleTextStyle: getSemiBoldStyle(fontSize: FontSize.s17, color: text),
    ),

    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.radiusLg),
        side: BorderSide(color: border),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        minimumSize: const Size(64, AppDesign.controlHeight),
        textStyle: buttonText,
        shape: controlShape,
        elevation: 0,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        minimumSize: const Size(64, AppDesign.controlHeight),
        textStyle: buttonText,
        shape: controlShape,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: text,
        minimumSize: const Size(64, AppDesign.controlHeight),
        side: BorderSide(color: border, width: 1.2),
        textStyle: buttonText.copyWith(color: text),
        shape: controlShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: isDark ? primary : ColorManager.primaryDarkColor,
        minimumSize: const Size(48, AppDesign.minTouchTarget),
        textStyle: getSemiBoldStyle(fontSize: FontSize.s14, color: primary),
        shape: controlShape,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: text,
        minimumSize: const Size(48, 48),
      ),
    ),
    // Legacy ButtonTheme (used by a few older widgets).
    buttonTheme: ButtonThemeData(
      shape: controlShape,
      buttonColor: primary,
      splashColor: primary.withValues(alpha: .12),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceMuted,
      contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 18),
      hintStyle: getRegularStyle(color: hint, fontSize: FontSize.s14),
      labelStyle: getMediumStyle(color: textMuted, fontSize: FontSize.s14),
      floatingLabelStyle: getMediumStyle(color: text, fontSize: FontSize.s14),
      helperStyle: getRegularStyle(color: textMuted, fontSize: FontSize.s12),
      errorStyle: getMediumStyle(color: error, fontSize: FontSize.s12),
      prefixIconColor: textMuted,
      suffixIconColor: textMuted,
      border: inputBorder(Colors.transparent),
      enabledBorder: inputBorder(Colors.transparent),
      disabledBorder: inputBorder(Colors.transparent),
      focusedBorder: inputBorder(ColorManager.primaryColor, 1.8),
      errorBorder: inputBorder(error),
      focusedErrorBorder: inputBorder(error, 1.6),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: primary,
      selectionColor: primary.withValues(alpha: .25),
      selectionHandleColor: primary,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: surface,
      selectedColor: primary,
      disabledColor: surfaceMuted,
      side: BorderSide(color: border),
      shape: const StadiumBorder(),
      labelStyle: getMediumStyle(fontSize: FontSize.s13, color: text),
      secondaryLabelStyle: getMediumStyle(
        fontSize: FontSize.s13,
        color: onPrimary,
      ),
      checkmarkColor: onPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.radiusXl),
      ),
      titleTextStyle: getBoldStyle(fontSize: FontSize.s18, color: text),
      contentTextStyle: getRegularStyle(
        fontSize: FontSize.s14,
        color: textMuted,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: surface,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDesign.radiusXl),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: getMediumStyle(
        fontSize: FontSize.s14,
        color: colorScheme.onInverseSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.radiusMd),
      ),
    ),
    dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(
      iconColor: textMuted,
      textColor: text,
      minVerticalPadding: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.radiusLg),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: primary,
      linearTrackColor: surfaceMuted,
      circularTrackColor: Colors.transparent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? onPrimary : textMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? primary : surfaceMuted,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? primary : border,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected)
                ? primary
                : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(onPrimary),
      side: BorderSide(color: textMuted, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? primary : textMuted,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: primary,
      inactiveTrackColor: surfaceMuted,
      trackHeight: 4,
      thumbColor: primary,
      overlayColor: primary.withValues(alpha: .12),
      valueIndicatorColor: primary,
      valueIndicatorTextStyle: getSemiBoldStyle(
        fontSize: FontSize.s12,
        color: onPrimary,
      ),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
      rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 10),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: onPrimary,
      unselectedLabelColor: textMuted,
      labelStyle: getBoldStyle(fontSize: FontSize.s14, color: onPrimary),
      unselectedLabelStyle: getMediumStyle(
        fontSize: FontSize.s14,
        color: textMuted,
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      indicator: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(AppDesign.radiusMd),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),

    // Role-based type scale. DefaultText maps its FontType values onto these
    // roles, so the sizes here set the baseline for the whole app.
    textTheme: TextTheme(
      displayLarge: getBoldStyle(color: text, fontSize: FontSize.s28),
      displayMedium: getMediumStyle(color: text, fontSize: FontSize.s20),
      displaySmall: getRegularStyle(
        color: textMuted,
        fontSize: FontSize.s13,
      ).copyWith(decoration: TextDecoration.lineThrough),
      headlineLarge: getSemiBoldStyle(color: text, fontSize: FontSize.s18),
      headlineMedium: getRegularStyle(color: text, fontSize: FontSize.s14),
      headlineSmall: getBoldStyle(color: text, fontSize: FontSize.s20),
      titleLarge: getBoldStyle(color: text, fontSize: FontSize.s18),
      titleMedium: getMediumStyle(color: text, fontSize: FontSize.s16),
      titleSmall: getRegularStyle(color: textMuted, fontSize: FontSize.s12),
      bodyLarge: getRegularStyle(color: text, fontSize: FontSize.s16),
      bodyMedium: getMediumStyle(color: text, fontSize: FontSize.s14),
      bodySmall: getRegularStyle(color: textMuted, fontSize: FontSize.s12),
      labelLarge: getSemiBoldStyle(color: text, fontSize: FontSize.s14),
      labelMedium: getMediumStyle(color: text, fontSize: FontSize.s12),
      labelSmall: getSemiBoldStyle(color: textMuted, fontSize: FontSize.s11),
    ),
  );
}
