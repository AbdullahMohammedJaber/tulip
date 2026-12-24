import 'package:tulip/core/server/servise.dart';
import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final String id;
  final String name;
  final String nameAr;
  final String iconAsset;
  final String description;
  final bool isActive;
  final int productsCount;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.iconAsset,
    this.description = '',
    this.isActive = true,
    this.productsCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';
    final nameEn = json['name_En']?.toString() ?? '';
    final nameAr = json['name_Ar']?.toString() ?? '';
    final logo = json['logo']?.toString() ?? '';
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: nameEn.trim().isNotEmpty ? nameEn : name,
      nameAr: nameAr.trim().isNotEmpty ? nameAr : name,
      description: json['description']?.toString() ?? '',
      isActive: json['isActive'] == true,
      productsCount: _parseInt(json['productsCount']),
      iconAsset: logo.trim().isNotEmpty ? ApiService.resolveImageUrl(logo) : '',
    );
  }

  String localizedName(String languageCode) {
    return languageCode == 'ar' && nameAr.trim().isNotEmpty ? nameAr : name;
  }

  bool get hasNetworkIcon => iconAsset.startsWith('http');

  @override
  List<Object?> get props => [
    id,
    name,
    nameAr,
    iconAsset,
    description,
    isActive,
    productsCount,
  ];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

class CategoryPaginationModel extends Equatable {
  final List<CategoryModel> items;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final int totalCount;
  final bool hasPreviousPage;
  final bool hasNextPage;

  const CategoryPaginationModel({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.totalCount,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  factory CategoryPaginationModel.empty() {
    return const CategoryPaginationModel(
      items: [],
      pageNumber: 1,
      pageSize: 10,
      totalPages: 1,
      totalCount: 0,
      hasPreviousPage: false,
      hasNextPage: false,
    );
  }

  factory CategoryPaginationModel.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return CategoryPaginationModel(
      items:
          items is List
              ? items
                  .whereType<Map>()
                  .map((item) => CategoryModel.fromJson(Map.from(item)))
                  .toList()
              : [],
      pageNumber: _parseInt(json['pageNumber']),
      pageSize: _parseInt(json['pageSize']),
      totalPages: _parseInt(json['totalPages']),
      totalCount: _parseInt(json['totalCount']),
      hasPreviousPage: json['hasPreviousPage'] == true,
      hasNextPage: json['hasNextPage'] == true,
    );
  }

  @override
  List<Object?> get props => [
    items,
    pageNumber,
    pageSize,
    totalPages,
    totalCount,
    hasPreviousPage,
    hasNextPage,
  ];
}
