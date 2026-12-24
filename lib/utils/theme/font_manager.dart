import 'package:flutter/material.dart';

class FontConstants {
  static const String fontFamily = "Tajawal";
}

/// Matches the static weights actually bundled for [FontConstants.fontFamily]
/// (Tajawal: ExtraLight/Light/Regular/Medium/Bold/ExtraBold/Black), so every
/// step below renders as its own hand-drawn weight instead of a synthesized
/// (faux-bold) approximation.
class FontWeightManager {
  static const FontWeight veryLight = FontWeight.w200;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w700;
  static const FontWeight bold = FontWeight.w800;
  static const FontWeight extraBold = FontWeight.w900;
}

class FontSize {
  static double s10 = 10.0;
  static double s11 = 11.0;
  static double s12 = 12.0;
  static double s13 = 13.0;
  static double s14 = 14.0;
  static double s15 = 15.0;
  static double s16 = 16.0;
  static double s17 = 17.0;
  static double s18 = 18.0;
  static double s20 = 20.0;
  static double s22 = 22.0;
  static double s24 = 24.0;
  static double s28 = 28.0;
  static double s32 = 32.0;
  static double s40 = 40.0;
  static double s25 = 25.0;
  static double s50 = 50.0;
}
