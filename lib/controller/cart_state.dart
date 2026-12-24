import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/models/cart_item_model.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:equatable/equatable.dart';

enum CartStatus { initial, loading, ready, failure }

class CartState extends Equatable {
  final CartStatus status;
  final List<CartItemModel> items;
  final String? message;
  final String currency;
  final double? subtotalAmount;
  final double? shippingCost;
  final double? discountAmount;
  final double? totalPrice;
  final int? serverTotalItems;
  final bool isApplyingCoupon;
  final String? appliedCouponCode;
  final String? removingProductId;
  final String? updatingProductId;
  final bool isClearingCart;

  const CartState({
    this.status = CartStatus.initial,
    this.items = const [],
    this.message,
    this.currency = '',
    this.subtotalAmount,
    this.shippingCost,
    this.discountAmount,
    this.totalPrice,
    this.serverTotalItems,
    this.isApplyingCoupon = false,
    this.appliedCouponCode,
    this.removingProductId,
    this.updatingProductId,
    this.isClearingCart = false,
  });

  bool containsProduct(ProductModel product) {
    return items.any((item) => item.product.id == product.id) ||
        product.isInCart;
  }

  double get subtotal =>
      subtotalAmount ?? items.fold(0, (sum, item) => sum + item.totalPrice);
  double get shipping => shippingCost ?? (items.isEmpty ? 0 : 10);
  double get discount =>
      discountAmount ?? (subtotal >= 500 ? subtotal * 0.1 : 0);
  double get tax =>
      AppStorage.taxEnabled
          ? (subtotal - discount) * AppStorage.taxPercentage / 100
          : 0;
  double get total => (totalPrice ?? subtotal + shipping - discount) + tax;
  int get totalItems =>
      serverTotalItems ?? items.fold(0, (sum, item) => sum + item.quantity);

  CartState copyWith({
    CartStatus? status,
    List<CartItemModel>? items,
    String? message,
    String? currency,
    double? subtotalAmount,
    double? shippingCost,
    double? discountAmount,
    double? totalPrice,
    int? serverTotalItems,
    bool? isApplyingCoupon,
    String? appliedCouponCode,
    String? removingProductId,
    String? updatingProductId,
    bool? isClearingCart,
    bool clearRemovingProduct = false,
    bool clearUpdatingProduct = false,
    bool clearAppliedCoupon = false,
    bool resetTotals = false,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      message: message,
      currency: currency ?? this.currency,
      subtotalAmount:
          resetTotals ? null : subtotalAmount ?? this.subtotalAmount,
      shippingCost: resetTotals ? null : shippingCost ?? this.shippingCost,
      discountAmount:
          resetTotals ? null : discountAmount ?? this.discountAmount,
      totalPrice: resetTotals ? null : totalPrice ?? this.totalPrice,
      serverTotalItems:
          resetTotals ? null : serverTotalItems ?? this.serverTotalItems,
      isApplyingCoupon: isApplyingCoupon ?? this.isApplyingCoupon,
      appliedCouponCode:
          clearAppliedCoupon
              ? null
              : appliedCouponCode ?? this.appliedCouponCode,
      removingProductId:
          clearRemovingProduct
              ? null
              : removingProductId ?? this.removingProductId,
      updatingProductId:
          clearUpdatingProduct
              ? null
              : updatingProductId ?? this.updatingProductId,
      isClearingCart: isClearingCart ?? this.isClearingCart,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    message,
    currency,
    subtotalAmount,
    shippingCost,
    discountAmount,
    totalPrice,
    serverTotalItems,
    isApplyingCoupon,
    appliedCouponCode,
    removingProductId,
    updatingProductId,
    isClearingCart,
  ];
}
