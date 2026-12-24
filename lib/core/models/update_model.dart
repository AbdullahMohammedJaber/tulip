import 'package:equatable/equatable.dart';

/// Mirrors the `/update` node in Firebase Realtime Database that drives the
/// force/optional update dialog. Keys match the console structure exactly
/// (`force_update_android`, `version_ios`, ...) so `toJson`/`fromJson`
/// round-trip against the live database without translation.
class UpdateModel extends Equatable {
  final bool forceUpdateAndroid;
  final bool forceUpdateIos;
  final bool showUpdateAndroid;
  final bool showUpdateIos;
  final String versionAndroid;
  final String versionIos;

  const UpdateModel({
    required this.forceUpdateAndroid,
    required this.forceUpdateIos,
    required this.showUpdateAndroid,
    required this.showUpdateIos,
    required this.versionAndroid,
    required this.versionIos,
  });

  /// Seed value written back to Firebase the first time the `/update` node
  /// doesn't exist yet, so a fresh/deleted database never forces an update
  /// against the version that just wrote it.
  factory UpdateModel.defaults(String currentVersion) {
    return UpdateModel(
      forceUpdateAndroid: false,
      forceUpdateIos: false,
      showUpdateAndroid: false,
      showUpdateIos: false,
      versionAndroid: currentVersion,
      versionIos: currentVersion,
    );
  }

  factory UpdateModel.fromSnapshot(dynamic value) {
    if (value is Map) {
      return UpdateModel.fromJson(Map<String, dynamic>.from(value));
    }
    return const UpdateModel(
      forceUpdateAndroid: false,
      forceUpdateIos: false,
      showUpdateAndroid: false,
      showUpdateIos: false,
      versionAndroid: '',
      versionIos: '',
    );
  }

  factory UpdateModel.fromJson(Map<String, dynamic> json) {
    return UpdateModel(
      forceUpdateAndroid: _readBool(json['force_update_android']),
      forceUpdateIos: _readBool(json['force_update_ios']),
      showUpdateAndroid: _readBool(json['show_update_android']),
      showUpdateIos: _readBool(json['show_update_ios']),
      versionAndroid: json['version_android']?.toString() ?? '',
      versionIos: json['version_ios']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'force_update_android': forceUpdateAndroid,
      'force_update_ios': forceUpdateIos,
      'show_update_android': showUpdateAndroid,
      'show_update_ios': showUpdateIos,
      'version_android': versionAndroid,
      'version_ios': versionIos,
    };
  }

  /// Returns -1/0/1 comparing two `x.y.z` version strings numerically
  /// (so "1.0.10" > "1.0.9", unlike a plain string comparison).
  static int compareVersions(String a, String b) {
    final partsA = a.trim().split('.');
    final partsB = b.trim().split('.');
    final length =
        partsA.length > partsB.length ? partsA.length : partsB.length;

    for (var i = 0; i < length; i++) {
      final valueA = i < partsA.length ? int.tryParse(partsA[i]) ?? 0 : 0;
      final valueB = i < partsB.length ? int.tryParse(partsB[i]) ?? 0 : 0;
      if (valueA != valueB) return valueA.compareTo(valueB);
    }
    return 0;
  }

  @override
  List<Object?> get props => [
    forceUpdateAndroid,
    forceUpdateIos,
    showUpdateAndroid,
    showUpdateIos,
    versionAndroid,
    versionIos,
  ];
}

bool _readBool(dynamic value) {
  if (value is bool) return value;
  if (value is String) return value.trim().toLowerCase() == 'true';
  if (value is num) return value != 0;
  return false;
}
