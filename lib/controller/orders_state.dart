import 'package:tulip/core/models/order_model.dart';
import 'package:equatable/equatable.dart';

enum OrdersStatus { initial, loading, success, failure }

class OrdersState extends Equatable {
  final OrdersStatus status;
  final List<OrderModel> orders;
  final int pageNumber;
  final int totalCount;
  final bool hasNextPage;
  final bool loadingMore;
  final String? message;
  final String? errorMessage;

  const OrdersState({
    this.status = OrdersStatus.initial,
    this.orders = const [],
    this.pageNumber = 1,
    this.totalCount = 0,
    this.hasNextPage = false,
    this.loadingMore = false,
    this.message,
    this.errorMessage,
  });

  OrdersState copyWith({
    OrdersStatus? status,
    List<OrderModel>? orders,
    int? pageNumber,
    int? totalCount,
    bool? hasNextPage,
    bool? loadingMore,
    String? message,
    String? errorMessage,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      pageNumber: pageNumber ?? this.pageNumber,
      totalCount: totalCount ?? this.totalCount,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
      message: message,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    orders,
    pageNumber,
    totalCount,
    hasNextPage,
    loadingMore,
    message,
    errorMessage,
  ];
}
