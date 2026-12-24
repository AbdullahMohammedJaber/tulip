import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class AppSettingsState extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;
  final int brandVersion;

  const AppSettingsState({
    this.themeMode = ThemeMode.light,
    this.locale = const Locale('ar'),
    this.brandVersion = 0,
  });

  bool get isDarkMode => themeMode == ThemeMode.dark;
  bool get isArabic => locale.languageCode == 'ar';

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    int? brandVersion,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      brandVersion: brandVersion ?? this.brandVersion,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale, brandVersion];
}
