import 'package:tulip/controller/app_settings_state.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/models/app_settings_model.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  final HttpClient _httpClient;

  AppSettingsCubit({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient(),
      super(
        AppSettingsState(
          themeMode: AppStorage.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
          locale: Locale(AppStorage.lang),
        ),
      ) {
    _applyStoredBrandSettings();
  }

  Future<void> toggleTheme(bool isDark) async {
    await AppStorage.saveTheme(isDark);
    emit(state.copyWith(themeMode: isDark ? ThemeMode.dark : ThemeMode.light));
  }

  Future<void> toggleLanguage() async {
    final locale = state.isArabic ? const Locale('en') : const Locale('ar');
    await setLocale(locale);
  }

  Future<void> setLocale(Locale locale) async {
    await AppStorage.saveLang(locale.languageCode);
    emit(state.copyWith(locale: locale));
  }

  Future<bool> loadRemoteSettings() async {
    try {
      final result = await _httpClient.request<AppSettingsModel>(
        path: ApiService.settings,
        method: RequestMethode.GET.name,
        withAuth: false,
        converter: AppSettingsModel.fromResponse,
      );

      if (!result.isSuccess || result.data == null) {
        _applyStoredBrandSettings();
        return false;
      }

      final settings = result.data!;
      await AppStorage.saveAppSettings(settings.toJson());
      _applyBrandSettings(settings);

      emit(state.copyWith(brandVersion: state.brandVersion + 1));
      return true;
    } catch (_) {
      _applyStoredBrandSettings();
      emit(state.copyWith(brandVersion: state.brandVersion + 1));
      return false;
    }
  }

  void _applyStoredBrandSettings() {
    final storedSettings = AppStorage.appSettings;
    if (storedSettings == null) return;
    _applyBrandSettings(AppSettingsModel.fromJson(storedSettings));
  }

  void _applyBrandSettings(AppSettingsModel settings) {
    ColorManager.applyBrandColors(
      primary: settings.primaryColor,
      secondary: settings.secondaryColor,
    );
  }
}
