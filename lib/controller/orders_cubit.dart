import 'package:tulip/core/mock_data/test_mode_data.dart';
import 'package:tulip/core/models/cart_item_model.dart';
import 'package:tulip/core/models/order_model.dart';
import 'package:tulip/controller/orders_state.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final HttpClient _httpClient;

  OrdersCubit({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient(),
      super(const OrdersState());

  Future<void> loadMyOrders({int pageNumber = 1}) async {
    emit(
      state.copyWith(
        status: OrdersStatus.loading,
        orders: pageNumber == 1 ? const [] : state.orders,
        pageNumber: pageNumber,
        loadingMore: pageNumber > 1,
      ),
    );

    if (testMode) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      emit(
        state.copyWith(
          status: OrdersStatus.success,
          orders: TestModeData.orders,
          pageNumber: 1,
          totalCount: TestModeData.orders.length,
          hasNextPage: false,
          loadingMore: false,
        ),
      );
      return;
    }

    final result = await _httpClient.request<OrdersPage>(
      path: ApiService.myOrders,
      method: RequestMethode.GET.name,
      queryParameters: {'PageNumber': pageNumber},
      converter:
          (json) =>
              json is Map
                  ? OrdersPage.fromJson(Map<String, dynamic>.from(json))
                  : const OrdersPage(
                    items: [],
                    pageNumber: 1,
                    pageSize: 10,
                    totalPages: 1,
                    totalCount: 0,
                    hasPreviousPage: false,
                    hasNextPage: false,
                  ),
    );

    if (!result.isSuccess || result.data == null) {
      emit(
        state.copyWith(
          status: OrdersStatus.failure,
          loadingMore: false,
          errorMessage: result.message?.toString() ?? 'unable_to_load_orders',
        ),
      );
      return;
    }

    final data = result.data!;
    emit(
      state.copyWith(
        status: OrdersStatus.success,
        orders: pageNumber == 1 ? data.items : [...state.orders, ...data.items],
        pageNumber: data.pageNumber,
        totalCount: data.totalCount,
        hasNextPage: data.hasNextPage,
        loadingMore: false,
      ),
    );
  }

  Future<void> loadNextPage() async {
    if (state.loadingMore || !state.hasNextPage) return;
    await loadMyOrders(pageNumber: state.pageNumber + 1);
  }

  Future<OrderModel?> fetchOrderDetails(OrderModel order) async {
    final orderId = order.numericId;
    if (testMode || orderId == null) return null;

    final result = await _httpClient.request<OrderModel>(
      path: ApiService.orderDetails,
      method: RequestMethode.GET.name,
      queryParameters: {'orderId': orderId},
      converter:
          (json) =>
              json is Map
                  ? OrderModel.fromJson(Map<String, dynamic>.from(json))
                  : throw Exception('Invalid order response'),
    );

    return result.isSuccess ? result.data : null;
  }

  OrderModel? createOrder({
    required List<CartItemModel> items,
    required double subtotal,
    required double shipping,
    required double discount,
  }) {
    if (items.isEmpty) {
      emit(state.copyWith(message: 'cart_empty'));
      return null;
    }

    final order = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: List<CartItemModel>.unmodifiable(items),
      itemsCount: items.fold(0, (sum, item) => sum + item.quantity),
      subtotal: subtotal,
      shipping: shipping,
      discount: discount,
      total: subtotal + shipping - discount,
      status: OrderStatus.pending,
    );
    emit(
      state.copyWith(
        orders: [order, ...state.orders],
        message: 'order_created',
      ),
    );
    return order;
  }
}
