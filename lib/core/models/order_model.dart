import 'package:tulip/core/models/cart_item_model.dart';
import 'package:equatable/equatable.dart';

enum OrderStatus {
  pending,
  confirmed,
  processing,
  ready,
  shipped,
  delivered,
  completed,
  cancelled,
  refunded,
}

class OrderModel extends Equatable {
  final String id;
  final int? numericId;
  final DateTime createdAt;
  final List<CartItemModel> items;
  final int itemsCount;
  final double subtotal;
  final double shipping;
  final double discount;
  final double tax;
  final double total;
  final OrderStatus status;
  final int? paymentStatus;
  final String? customerName;
  final String? customerPhone;
  final String? deliveryAddress;
  final String? notes;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  const OrderModel({
    required this.id,
    this.numericId,
    required this.createdAt,
    this.items = const [],
    this.itemsCount = 0,
    required this.subtotal,
    required this.shipping,
    required this.discount,
    this.tax = 0,
    required this.total,
    required this.status,
    this.paymentStatus,
    this.customerName,
    this.customerPhone,
    this.deliveryAddress,
    this.notes,
    this.completedAt,
    this.cancelledAt,
  });

  String get statusKey {
    switch (status) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.confirmed:
        return 'confirmed';
      case OrderStatus.processing:
        return 'processing';
      case OrderStatus.ready:
        return 'ready';
      case OrderStatus.shipped:
        return 'shipped';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.completed:
        return 'completed';
      case OrderStatus.cancelled:
        return 'cancelled';
      case OrderStatus.refunded:
        return 'refunded';
    }
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    final parsedItems =
        items is List
            ? items
                .whereType<Map>()
                .map((item) => CartItemModel.fromJson(Map.from(item)))
                .toList()
            : const <CartItemModel>[];

    final subtotal = _readDouble(json, ['subTotal', 'subtotal']) ?? 0;
    final shipping =
        _readDouble(json, ['deliveryFee', 'shipping', 'shippingCost']) ?? 0;
    final discount = _readDouble(json, ['discountAmount', 'discount']) ?? 0;
    final tax = _readDouble(json, ['taxAmount']) ?? 0;
    final total =
        _readDouble(json, ['totalAmount', 'total']) ??
        (subtotal + shipping + tax - discount);
    final orderNumber = json['order_Number']?.toString().trim();
    final orderId = json['orderId']?.toString();

    return OrderModel(
      id:
          orderNumber != null && orderNumber.isNotEmpty
              ? orderNumber
              : (orderId != null && orderId.trim().isNotEmpty
                  ? orderId
                  : json['id']?.toString() ?? ''),
      numericId: _readInt(json, ['id']),
      createdAt:
          DateTime.tryParse(json['created_At']?.toString() ?? '') ??
          DateTime.tryParse(json['orderDate']?.toString() ?? '') ??
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      items: parsedItems,
      itemsCount: _readInt(json, ['itemsCount']) ?? parsedItems.length,
      subtotal: subtotal,
      shipping: shipping,
      discount: discount,
      tax: tax,
      total: total,
      status: _parseStatus(json['status']),
      paymentStatus: _readInt(json, ['paymentStatus']),
      customerName: _readNullableString(json, ['customerName']),
      customerPhone: _readNullableString(json, ['customerPhone']),
      deliveryAddress: _readNullableString(json, ['deliveryAddress']),
      notes: _readNullableString(json, ['notes']),
      completedAt: DateTime.tryParse(json['completedAt']?.toString() ?? ''),
      cancelledAt: DateTime.tryParse(json['cancelledAt']?.toString() ?? ''),
    );
  }

  @override
  List<Object?> get props => [
    id,
    numericId,
    createdAt,
    items,
    itemsCount,
    subtotal,
    shipping,
    discount,
    tax,
    total,
    status,
    paymentStatus,
    customerName,
    customerPhone,
    deliveryAddress,
    notes,
    completedAt,
    cancelledAt,
  ];

  static OrderStatus _parseStatus(dynamic value) {
    if (value is num) {
      switch (value.toInt()) {
        case 1:
          return OrderStatus.pending;
        case 2:
          return OrderStatus.confirmed;
        case 3:
          return OrderStatus.processing;
        case 4:
          return OrderStatus.ready;
        case 5:
          return OrderStatus.shipped;
        case 6:
          return OrderStatus.delivered;
        case 7:
          return OrderStatus.completed;
        case 8:
          return OrderStatus.cancelled;
        case 9:
          return OrderStatus.refunded;
      }
    }

    switch (value?.toString().trim().toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'confirmed':
        return OrderStatus.confirmed;
      case 'processing':
        return OrderStatus.processing;
      case 'ready':
        return OrderStatus.ready;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
      case 'canceled':
        return OrderStatus.cancelled;
      case 'refunded':
        return OrderStatus.refunded;
      default:
        return OrderStatus.pending;
    }
  }

  static double? _readDouble(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static int? _readInt(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static String? _readNullableString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }
}

class OrdersPage extends Equatable {
  final List<OrderModel> items;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final int totalCount;
  final bool hasPreviousPage;
  final bool hasNextPage;

  const OrdersPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.totalCount,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  factory OrdersPage.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return OrdersPage(
      items:
          items is List
              ? items
                  .whereType<Map>()
                  .map((item) => OrderModel.fromJson(Map.from(item)))
                  .toList()
              : const [],
      pageNumber: _readInt(json, 'pageNumber') ?? 1,
      pageSize: _readInt(json, 'pageSize') ?? 10,
      totalPages: _readInt(json, 'totalPages') ?? 1,
      totalCount: _readInt(json, 'totalCount') ?? 0,
      hasPreviousPage:
          json['hasPreviousPage'] == true ||
          (_readInt(json, 'pageNumber') ?? 1) > 1,
      hasNextPage:
          json['hasNextPage'] == true ||
          (_readInt(json, 'pageNumber') ?? 1) <
              (_readInt(json, 'totalPages') ?? 1),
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

  static int? _readInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
