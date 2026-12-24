import 'package:tulip/core/server/servise.dart';
import 'package:equatable/equatable.dart';

class AppSettingsModel extends Equatable {
  final int id;
  final String storeNameAr;
  final String storeNameEn;
  final String appLogoUrl;
  final String primaryColor;
  final String secondaryColor;
  final String androidAppUrl;
  final String iosAppUrl;
  final String instagramUrl;
  final String facebookUrl;
  final String xUrl;
  final String tiktokUrl;
  final String snapchatUrl;
  final String youtubeUrl;
  final String phoneNumber;
  final String whatsAppNumber;
  final String email;
  final String googleMapUrl;
  final double latitude;
  final double longitude;
  final String currency;
  final bool taxEnabled;
  final double taxPercentage;
  final bool isShippingFree;
  final String warrantyPeriodEn;
  final String warrantyPeriodAr;
  final String returnPeriodEn;
  final String returnPeriodAr;

  const AppSettingsModel({
    required this.id,
    required this.storeNameAr,
    required this.storeNameEn,
    required this.appLogoUrl,
    required this.primaryColor,
    required this.secondaryColor,
    required this.androidAppUrl,
    required this.iosAppUrl,
    required this.instagramUrl,
    required this.facebookUrl,
    required this.xUrl,
    required this.tiktokUrl,
    required this.snapchatUrl,
    required this.youtubeUrl,
    required this.phoneNumber,
    required this.whatsAppNumber,
    required this.email,
    required this.googleMapUrl,
    required this.latitude,
    required this.longitude,
    required this.currency,
    required this.taxEnabled,
    required this.taxPercentage,
    this.isShippingFree = false,
    this.warrantyPeriodEn = '',
    this.warrantyPeriodAr = '',
    this.returnPeriodEn = '',
    this.returnPeriodAr = '',
  });

  factory AppSettingsModel.fromResponse(dynamic json) {
    if (json is Map) {
      return AppSettingsModel.fromJson(Map<String, dynamic>.from(json));
    }

    throw Exception('Invalid settings response');
  }

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      id: json['id'] is int ? json['id'] as int : 0,
      storeNameAr: json['store_Name_Ar']?.toString() ?? '',
      storeNameEn: json['store_Name_En']?.toString() ?? '',
      appLogoUrl: ApiService.resolveImageUrl(json['logo']?.toString() ?? ''),
      primaryColor: json['primary_Color']?.toString() ?? '',
      secondaryColor: json['secondary_Color']?.toString() ?? '',
      androidAppUrl: json['android_App_Url']?.toString() ?? '',
      iosAppUrl: json['ioS_App_Url']?.toString() ?? '',
      instagramUrl: json['instagram_Url']?.toString() ?? '',
      facebookUrl: json['facebook_Url']?.toString() ?? '',
      xUrl: json['x_Url']?.toString() ?? '',
      tiktokUrl: json['tikTok_Url']?.toString() ?? '',
      snapchatUrl: json['snapchat_Url']?.toString() ?? '',
      youtubeUrl: json['youtube_Url']?.toString() ?? '',
      phoneNumber: json['phone_Number']?.toString() ?? '',
      whatsAppNumber: json['whatsApp_Number']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      googleMapUrl: json['google_Map_Url']?.toString() ?? '',
      latitude: _readDouble(json['latitude']),
      longitude: _readDouble(json['longitude']),
      currency: json['currency']?.toString() ?? '',
      taxEnabled: json['tax_Enabled'] == true,
      taxPercentage: _readDouble(json['tax_Percentage']),
      isShippingFree: json['is_Shipping_Free'] == true,
      warrantyPeriodEn: json['warranty_Period_En']?.toString() ?? '',
      warrantyPeriodAr: json['warranty_Period_Ar']?.toString() ?? '',
      returnPeriodEn: json['return_Period_En']?.toString() ?? '',
      returnPeriodAr: json['return_Period_Ar']?.toString() ?? '',
    );
  }

  // Mirrors the same key names `fromJson` reads, so that caching this map
  // via AppStorage and re-parsing it with `fromJson` on the next cold start
  // (before the network call resolves) round-trips correctly.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_Name_Ar': storeNameAr,
      'store_Name_En': storeNameEn,
      'logo': appLogoUrl,
      'primary_Color': primaryColor,
      'secondary_Color': secondaryColor,
      'android_App_Url': androidAppUrl,
      'ioS_App_Url': iosAppUrl,
      'instagram_Url': instagramUrl,
      'facebook_Url': facebookUrl,
      'x_Url': xUrl,
      'tikTok_Url': tiktokUrl,
      'snapchat_Url': snapchatUrl,
      'youtube_Url': youtubeUrl,
      'phone_Number': phoneNumber,
      'whatsApp_Number': whatsAppNumber,
      'email': email,
      'google_Map_Url': googleMapUrl,
      'latitude': latitude,
      'longitude': longitude,
      'currency': currency,
      'tax_Enabled': taxEnabled,
      'tax_Percentage': taxPercentage,
      'is_Shipping_Free': isShippingFree,
      'warranty_Period_En': warrantyPeriodEn,
      'warranty_Period_Ar': warrantyPeriodAr,
      'return_Period_En': returnPeriodEn,
      'return_Period_Ar': returnPeriodAr,
    };
  }

  String localizedStoreName(String languageCode) {
    return languageCode == 'ar' && storeNameAr.trim().isNotEmpty
        ? storeNameAr
        : storeNameEn;
  }

  String localizedWarrantyPeriod(String languageCode) {
    return languageCode == 'ar' && warrantyPeriodAr.trim().isNotEmpty
        ? warrantyPeriodAr
        : warrantyPeriodEn;
  }

  String localizedReturnPeriod(String languageCode) {
    return languageCode == 'ar' && returnPeriodAr.trim().isNotEmpty
        ? returnPeriodAr
        : returnPeriodEn;
  }

  @override
  List<Object?> get props => [
    id,
    storeNameAr,
    storeNameEn,
    appLogoUrl,
    primaryColor,
    secondaryColor,
    androidAppUrl,
    iosAppUrl,
    instagramUrl,
    facebookUrl,
    xUrl,
    tiktokUrl,
    snapchatUrl,
    youtubeUrl,
    phoneNumber,
    whatsAppNumber,
    email,
    googleMapUrl,
    latitude,
    longitude,
    currency,
    taxEnabled,
    taxPercentage,
    isShippingFree,
    warrantyPeriodEn,
    warrantyPeriodAr,
    returnPeriodEn,
    returnPeriodAr,
  ];
}

double _readDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
