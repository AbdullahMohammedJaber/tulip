import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/mock_data/test_mode_data.dart';
import 'package:tulip/core/models/cart_item_model.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  final HttpClient _httpClient;

  CartCubit({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient(),
      super(const CartState(status: CartStatus.ready));

  bool containsProduct(ProductModel product) => state.containsProduct(product);

  Future<void> loadCart() async {
    emit(state.copyWith(status: CartStatus.loading));

    if (testMode) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      emit(
        state.copyWith(
          status: CartStatus.ready,
          items: TestModeData.cartItems,
          resetTotals: true,
        ),
      );
      return;
    }

    final result = await _httpClient.request<Map<String, dynamic>>(
      path: ApiService.cart,
      method: RequestMethode.GET.name,
      converter:
          (json) =>
              json is Map
                  ? Map<String, dynamic>.from(json)
                  : <String, dynamic>{},
    );

    if (!result.isSuccess || result.data == null) {
      _emitCartFailure(result.message);
      return;
    }

    emit(_stateFromCartJson(result.data!));
  }

  Future<bool> addProduct(
    ProductModel product, {
    String? productVariantId,
    int quantity = 1,
  }) async {
    final items = [...state.items];
    if (containsProduct(product)) {
      emit(
        state.copyWith(
          status: CartStatus.ready,
          message: 'already_cart_message',
        ),
      );
      return false;
    }

    if (testMode) {
      items.add(
        CartItemModel(
          product: product,
          quantity: quantity,
          productVariantId: productVariantId,
        ),
      );
      emit(
        state.copyWith(
          status: CartStatus.ready,
          items: items,
          message: 'added_cart_message',
          resetTotals: true,
        ),
      );
      return true;
    }

    emit(state.copyWith(status: CartStatus.loading));
    final data = <String, dynamic>{'quantity': quantity};
    if (productVariantId != null && productVariantId.trim().isNotEmpty) {
      data['variant_Id'] = int.tryParse(productVariantId) ?? productVariantId;
    }

    final result = await _httpClient.request<dynamic>(
      path: ApiService.cartAddToCart,
      method: RequestMethode.POST.name,
      data: data,
    );

    var added = false;
    if (result.isSuccess) {
      items.add(
        CartItemModel(
          product: product,
          quantity: quantity,
          productVariantId: productVariantId,
        ),
      );
      emit(
        state.copyWith(
          status: CartStatus.ready,
          items: items,
          message: 'added_cart_message',
          resetTotals: true,
        ),
      );
      await loadCart();
      added = true;
    } else {
      _emitCartFailure(result.message);
    }
    return added;
  }

  Future<bool> addProductIfNeeded(
    ProductModel product, {
    String? productVariantId,
    int quantity = 1,
  }) async {
    if (containsProduct(product)) {
      emit(
        state.copyWith(
          status: CartStatus.ready,
          message: 'already_cart_message',
        ),
      );
      return false;
    }
    return addProduct(
      product,
      productVariantId: productVariantId,
      quantity: quantity,
    );
  }

  Future<bool> applyCoupon(String code) async {
    if (state.isApplyingCoupon) return false;

    final normalizedCode = code.trim();
    if (normalizedCode.isEmpty) {
      emit(
        state.copyWith(status: CartStatus.ready, message: 'coupon_required'),
      );
      return false;
    }

    if (testMode) {
      emit(
        state.copyWith(
          status: CartStatus.ready,
          message: 'coupon_applied',
          isApplyingCoupon: false,
          appliedCouponCode: normalizedCode,
        ),
      );
      return true;
    }

    emit(state.copyWith(isApplyingCoupon: true));
    final result = await _httpClient.request<dynamic>(
      path: ApiService.cartCoupon,
      method: RequestMethode.GET.name,
      queryParameters: {'code': normalizedCode, 'subtotal': state.subtotal},
    );

    if (!result.isSuccess) {
      emit(state.copyWith(isApplyingCoupon: false));
      _emitCartFailure(result.message);
      return false;
    }

    emit(
      state.copyWith(
        status: CartStatus.ready,
        message: 'coupon_applied',
        isApplyingCoupon: false,
        appliedCouponCode: normalizedCode,
        resetTotals: true,
      ),
    );
    await loadCart();
    return true;
  }

  Future<void> removeProduct(String productId) async {
    if (state.removingProductId == productId) return;

    if (testMode) {
      emit(
        state.copyWith(
          status: CartStatus.ready,
          items:
              state.items
                  .where((item) => item.operationId != productId)
                  .toList(),
          message: 'removed_cart_message',
          resetTotals: true,
        ),
      );
      return;
    }

    emit(state.copyWith(removingProductId: productId));
    final result = await _httpClient.request<dynamic>(
      path: ApiService.cartRemoveItem,
      method: RequestMethode.POST.name,
      queryParameters: {'cartItemId': productId},
    );

    if (!result.isSuccess) {
      emit(state.copyWith(clearRemovingProduct: true));
      _emitCartFailure(result.message);
      return;
    }

    emit(
      state.copyWith(
        status: CartStatus.ready,
        items:
            state.items.where((item) => item.operationId != productId).toList(),
        message: 'removed_cart_message',
        clearRemovingProduct: true,
        resetTotals: true,
      ),
    );
    await loadCart();
  }

  Future<void> increaseQuantity(String productId) async {
    final current = state.items.where((item) => item.operationId == productId);
    if (current.isEmpty) return;

    final item = current.first;
    final nextQuantity =
        item.quantity < item.product.stock ? item.quantity + 1 : item.quantity;
    if (nextQuantity == item.quantity) return;

    await _updateQuantity(productId: productId, quantity: nextQuantity);
  }

  Future<void> decreaseQuantity(String productId) async {
    final current = state.items.where((item) => item.operationId == productId);
    if (current.isEmpty) return;

    final item = current.first;
    if (item.quantity <= 1) {
      await removeProduct(productId);
      return;
    }

    await _updateQuantity(productId: productId, quantity: item.quantity - 1);
  }

  Future<void> _updateQuantity({
    required String productId,
    required int quantity,
  }) async {
    if (state.updatingProductId == productId) return;

    if (testMode) {
      final items =
          state.items.map((item) {
            if (item.operationId != productId) return item;
            return item.copyWith(quantity: quantity);
          }).toList();
      emit(
        state.copyWith(
          status: CartStatus.ready,
          items: items,
          resetTotals: true,
        ),
      );
      return;
    }

    emit(state.copyWith(updatingProductId: productId));
    final result = await _httpClient.request<dynamic>(
      path: ApiService.cartUpdateQuantity,
      method: RequestMethode.POST.name,
      queryParameters: {'cartItemId': productId},
      data: {'quantity': quantity},
    );

    if (!result.isSuccess) {
      emit(state.copyWith(clearUpdatingProduct: true));
      _emitCartFailure(result.message);
      return;
    }

    final items =
        state.items.map((item) {
          if (item.operationId != productId) return item;
          return item.copyWith(quantity: quantity);
        }).toList();
    emit(
      state.copyWith(
        status: CartStatus.ready,
        items: items,
        clearUpdatingProduct: true,
        resetTotals: true,
      ),
    );
    await loadCart();
  }

  void clearCart({bool silent = false}) {
    emit(
      state.copyWith(
        status: CartStatus.ready,
        items: const [],
        message: silent ? null : 'cart_cleared',
        clearAppliedCoupon: true,
        resetTotals: true,
      ),
    );
  }

  Future<bool> clearAllItems() async {
    if (state.isClearingCart || state.items.isEmpty) return false;

    if (testMode) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      emit(
        state.copyWith(
          status: CartStatus.ready,
          items: const [],
          message: 'cart_cleared',
          isClearingCart: false,
          clearAppliedCoupon: true,
          resetTotals: true,
        ),
      );
      return true;
    }

    emit(state.copyWith(isClearingCart: true));
    final result = await _httpClient.request<dynamic>(
      path: ApiService.cartClearCart,
      method: RequestMethode.POST.name,
    );

    if (!result.isSuccess) {
      emit(state.copyWith(isClearingCart: false));
      _emitCartFailure(result.message);
      return false;
    }

    emit(
      state.copyWith(
        status: CartStatus.ready,
        items: const [],
        message: 'cart_cleared',
        isClearingCart: false,
        clearAppliedCoupon: true,
        resetTotals: true,
      ),
    );
    return true;
  }

  void _emitCartFailure(dynamic message) {
    emit(
      state.copyWith(
        status: CartStatus.failure,
        message: message?.toString() ?? 'No Internet Connection',
      ),
    );
  }

  CartState _stateFromCartJson(Map<String, dynamic> json) {
    final items = json['items'];
    return state.copyWith(
      status: CartStatus.ready,
      items:
          items is List
              ? items
                  .whereType<Map>()
                  .map((item) => CartItemModel.fromJson(Map.from(item)))
                  .toList()
              : const [],
      currency: json['currency']?.toString() ?? AppStorage.currency,
      subtotalAmount:
          _readDouble(json, 'subtotal') ?? _readDouble(json, 'subTotal'),
      shippingCost: _readDouble(json, 'shippingCost'),
      discountAmount: _readDouble(json, 'discountAmount'),
      totalPrice: _readDouble(json, 'totalPrice'),
      serverTotalItems:
          _readInt(json, 'items_Count') ?? _readInt(json, 'totalItems'),
      isApplyingCoupon: false,
      clearRemovingProduct: true,
      clearUpdatingProduct: true,
    );
  }

  double? _readDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  int? _readInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
