import 'package:equatable/equatable.dart';

class AddressModel extends Equatable {
  final int id;
  final String name;
  final String phone;
  final int deliveryAreaId;
  final String deliveryAreaNameAr;
  final String deliveryAreaNameEn;
  final double deliveryFee;
  final String block;
  final String street;
  final String avenue;
  final String building;
  final String floor;
  final String apartment;
  final String additionalDirections;
  final String googleMapLocation;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.name,
    this.phone = '',
    required this.deliveryAreaId,
    this.deliveryAreaNameAr = '',
    this.deliveryAreaNameEn = '',
    this.deliveryFee = 0,
    this.block = '',
    this.street = '',
    this.avenue = '',
    this.building = '',
    this.floor = '',
    this.apartment = '',
    this.additionalDirections = '',
    this.googleMapLocation = '',
    this.isDefault = false,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final deliveryArea = json['delivery_Area'];
    final deliveryAreaMap =
        deliveryArea is Map
            ? Map<String, dynamic>.from(deliveryArea)
            : const <String, dynamic>{};
    return AddressModel(
      id: _readInt(json, ['id', 'addressId']),
      name: _readString(json, ['name', 'title']),
      phone: _readString(json, ['phone']),
      deliveryAreaId: _readInt(json, ['delivery_Area_Id', 'deliveryAreaId']),
      deliveryAreaNameAr: _readString(json, [
        'delivery_Area_Name_Ar',
      ], fallback: _readString(deliveryAreaMap, ['name_Ar'])),
      deliveryAreaNameEn: _readString(json, [
        'delivery_Area_Name_En',
      ], fallback: _readString(deliveryAreaMap, ['name_En'])),
      deliveryFee: _readDouble(json, ['delivery_Fee']),
      block: _readString(json, ['block']),
      street: _readString(json, ['street']),
      avenue: _readString(json, ['avenue']),
      building: _readString(json, ['building', 'houseNumber']),
      floor: _readString(json, ['floor']),
      apartment: _readString(json, ['apartment']),
      additionalDirections: _readString(json, [
        'additional_Directions',
        'extraDirections',
      ]),
      googleMapLocation: _readString(json, ['google_Map_Location']),
      isDefault: json['is_Default'] == true || json['isDefault'] == true,
    );
  }

  String localizedDeliveryAreaName(String languageCode) {
    return languageCode == 'ar' && deliveryAreaNameAr.trim().isNotEmpty
        ? deliveryAreaNameAr
        : deliveryAreaNameEn;
  }

  String addressSummary(String languageCode) {
    return [
      localizedDeliveryAreaName(languageCode),
      block.isNotEmpty ? 'Block $block' : '',
      street.isNotEmpty ? 'Street $street' : '',
      building.isNotEmpty ? 'Building $building' : '',
    ].where((part) => part.trim().isNotEmpty).join(', ');
  }

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    deliveryAreaId,
    deliveryAreaNameAr,
    deliveryAreaNameEn,
    deliveryFee,
    block,
    street,
    avenue,
    building,
    floor,
    apartment,
    additionalDirections,
    googleMapLocation,
    isDefault,
  ];
}

class DeliveryAreaModel extends Equatable {
  final int id;
  final String nameAr;
  final String nameEn;
  final double deliveryFee;
  final double minimumOrderAmount;
  final bool isActive;

  const DeliveryAreaModel({
    required this.id,
    this.nameAr = '',
    this.nameEn = '',
    this.deliveryFee = 0,
    this.minimumOrderAmount = 0,
    this.isActive = true,
  });

  factory DeliveryAreaModel.fromJson(Map<String, dynamic> json) {
    return DeliveryAreaModel(
      id: _readInt(json, ['id']),
      nameAr: _readString(json, ['name_Ar']),
      nameEn: _readString(json, ['name_En']),
      deliveryFee: _readDouble(json, ['delivery_Fee']),
      minimumOrderAmount: _readDouble(json, ['minimum_Order_Amount']),
      isActive: json['is_Active'] != false,
    );
  }

  String localizedName(String languageCode) {
    return languageCode == 'ar' && nameAr.trim().isNotEmpty ? nameAr : nameEn;
  }

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameEn,
    deliveryFee,
    minimumOrderAmount,
    isActive,
  ];
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return fallback;
}

int _readInt(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
  }
  return 0;
}

double _readDouble(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) return parsed;
    }
  }
  return 0;
}
