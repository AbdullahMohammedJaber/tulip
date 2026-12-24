import 'package:equatable/equatable.dart';

class NotificationModel extends Equatable {
  final int id;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final bool isRead;
  final int type;
  final String createdAt;

  const NotificationModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.isRead,
    required this.type,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _readInt(json, 'id') ?? 0,
      titleAr: json['title_Ar']?.toString() ?? '',
      titleEn: json['title_En']?.toString() ?? '',
      bodyAr: json['body_Ar']?.toString() ?? '',
      bodyEn: json['body_En']?.toString() ?? '',
      isRead: json['is_Read'] == true,
      type: _readInt(json, 'type') ?? 0,
      createdAt: json['created_At']?.toString() ?? '',
    );
  }

  String localizedTitle(String languageCode) {
    return languageCode == 'ar' && titleAr.trim().isNotEmpty
        ? titleAr
        : titleEn;
  }

  String localizedBody(String languageCode) {
    return languageCode == 'ar' && bodyAr.trim().isNotEmpty ? bodyAr : bodyEn;
  }

  @override
  List<Object?> get props => [
    id,
    titleAr,
    titleEn,
    bodyAr,
    bodyEn,
    isRead,
    type,
    createdAt,
  ];
}

class NotificationPage extends Equatable {
  final List<NotificationModel> items;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final int totalCount;
  final bool hasPreviousPage;
  final bool hasNextPage;

  const NotificationPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.totalCount,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  factory NotificationPage.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return NotificationPage(
      items:
          items is List
              ? items
                  .whereType<Map>()
                  .map(
                    (item) => NotificationModel.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
              : const [],
      pageNumber: _readInt(json, 'pageNumber') ?? 1,
      pageSize: _readInt(json, 'pageSize') ?? 10,
      totalPages: _readInt(json, 'totalPages') ?? 0,
      totalCount: _readInt(json, 'totalCount') ?? 0,
      hasPreviousPage:
          json['hasPreviousPage'] == true ||
          (_readInt(json, 'pageNumber') ?? 1) > 1,
      hasNextPage:
          json['hasNextPage'] == true ||
          (_readInt(json, 'pageNumber') ?? 1) <
              (_readInt(json, 'totalPages') ?? 0),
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

int? _readInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
