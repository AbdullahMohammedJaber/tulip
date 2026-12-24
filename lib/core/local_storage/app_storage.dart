import 'package:get_storage/get_storage.dart';

class AppStorage {
  AppStorage._();

  static final GetStorage _box = GetStorage();

  static const String isLoginKey = 'isLogin';
  static const String userKey = 'user';
  static const String tokenKey = 'token';
  static const String langKey = 'getLang';
  static const String themeKey = 'getTheme';
  static const String appSettingsKey = 'appSettings';
  static const String notificationPermissionAskedKey =
      'notificationPermissionAsked';
  static const List<String> contactSettingKeys = [
    'phone',
    'whatsapp',
    'email',
    'address',
    'facebook',
    'instagram',
    'x',
    'tiktok',
    'snapchat',
    'youtube',
  ];

  static bool get isLogin => _box.read<bool>(isLoginKey) ?? false;

  static String get lang {
    final value = _box.read(langKey);
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return 'ar';
  }

  static bool get isDarkTheme => _box.read<String>(themeKey) == 'dark';

  static bool get hasLangPreference => _box.hasData(langKey);

  static bool get hasAskedNotificationPermission =>
      _box.read<bool>(notificationPermissionAskedKey) ?? false;

  static Future<void> markNotificationPermissionAsked() async {
    await _box.write(notificationPermissionAskedKey, true);
  }

  static Map<String, dynamic>? get appSettings {
    final value = _box.read(appSettingsKey);
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  static String? get appName {
    final settings = appSettings;
    if (settings == null) return null;
    final isArabic = lang == 'ar';
    final primaryKey = isArabic ? 'store_Name_Ar' : 'store_Name_En';
    final secondaryKey = isArabic ? 'store_Name_En' : 'store_Name_Ar';

    final primary = settings[primaryKey];
    if (primary is String && primary.trim().isNotEmpty) return primary.trim();

    final secondary = settings[secondaryKey];
    if (secondary is String && secondary.trim().isNotEmpty) {
      return secondary.trim();
    }
    return null;
  }

  static String? get appLogoUrl {
    final value = appSettings?['logo'];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static String get currency {
    final value = appSettings?['currency'];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return 'KWD';
  }

  static bool get taxEnabled {
    return appSettings?['tax_Enabled'] == true;
  }

  static double get taxPercentage {
    final value = appSettings?['tax_Percentage'];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static bool get isShippingFree {
    return appSettings?['is_Shipping_Free'] == true;
  }

  static String? get warrantyPeriod {
    final isArabic = lang == 'ar';
    final primaryKey = isArabic ? 'warranty_Period_Ar' : 'warranty_Period_En';
    final secondaryKey = isArabic ? 'warranty_Period_En' : 'warranty_Period_Ar';
    return appSettingValue(primaryKey) ?? appSettingValue(secondaryKey);
  }

  static String? get returnPeriod {
    final isArabic = lang == 'ar';
    final primaryKey = isArabic ? 'return_Period_Ar' : 'return_Period_En';
    final secondaryKey = isArabic ? 'return_Period_En' : 'return_Period_Ar';
    return appSettingValue(primaryKey) ?? appSettingValue(secondaryKey);
  }

  static String? get androidAppUrl {
    final value = appSettings?['android_App_Url'];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static String? get iosAppUrl {
    final value = appSettings?['ioS_App_Url'];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static String? appSettingValue(String key) {
    final value = appSettings?[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static Map<String, String> get contactSettings {
    final settings = appSettings;
    if (settings == null) return const {};

    final candidates = <String, String>{
      'phone': settings['phone_Number']?.toString() ?? '',
      'whatsapp': settings['whatsApp_Number']?.toString() ?? '',
      'email': settings['email']?.toString() ?? '',
      'address': settings['google_Map_Url']?.toString() ?? '',
      'facebook': settings['facebook_Url']?.toString() ?? '',
      'instagram': settings['instagram_Url']?.toString() ?? '',
      'x': settings['x_Url']?.toString() ?? '',
      'tiktok': settings['tikTok_Url']?.toString() ?? '',
      'snapchat': settings['snapchat_Url']?.toString() ?? '',
      'youtube': settings['youtube_Url']?.toString() ?? '',
    };

    final links = <String, String>{};
    for (final key in contactSettingKeys) {
      final value = candidates[key]?.trim();
      if (value != null && value.isNotEmpty) {
        links[key] = value;
      }
    }
    return links;
  }

  static String? get token {
    final value = _box.read(tokenKey);
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static Map<String, dynamic>? get user {
    final value = _box.read(userKey);
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  static int? get userId {
    final value = user?['userId'];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String? get refreshToken {
    final value = user?['refreshToken'];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static String? get email {
    final value = user?['email'];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static String? get fullName {
    final value = user?['fullName'];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static Future<void> saveLogin({
    required Map<String, dynamic> user,
    String? token,
  }) async {
    await _box.write(isLoginKey, true);
    await _box.write(userKey, user);

    if (token != null && token.trim().isNotEmpty) {
      await _box.write(tokenKey, token.trim());
    }
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final currentUser = AppStorage.user ?? <String, dynamic>{};
    await _box.write(userKey, {...currentUser, ...user});
  }

  static Future<void> saveLang(String languageCode) async {
    await _box.write(langKey, languageCode == 'en' ? 'en' : 'ar');
  }

  static Future<void> saveTheme(bool isDark) async {
    await _box.write(themeKey, isDark ? 'dark' : 'light');
  }

  static Future<void> saveAppSettings(Map<String, dynamic> settings) async {
    await _box.write(appSettingsKey, settings);
  }

  static Future<void> logout() async {
    await _box.write(isLoginKey, false);
    await _box.remove(userKey);
    await _box.remove(tokenKey);
  }
}
