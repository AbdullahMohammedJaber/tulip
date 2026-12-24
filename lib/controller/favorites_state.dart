import 'package:tulip/core/models/product_model.dart';
import 'package:equatable/equatable.dart';

enum FavoritesStatus { initial, loading, success, failure }

class FavoritesState extends Equatable {
  final FavoritesStatus status;
  final List<ProductModel> products;
  final Set<String> addedProductIds;
  final Set<String> removedProductIds;
  final String? errorMessage;
  final String? message;

  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.products = const [],
    this.addedProductIds = const {},
    this.removedProductIds = const {},
    this.errorMessage,
    this.message,
  });

  bool isFavorite(String productId) {
    return products.any((product) => product.id == productId);
  }

  bool isFavoriteProduct(ProductModel product) {
    if (removedProductIds.contains(product.id)) return false;
    if (addedProductIds.contains(product.id) || isFavorite(product.id)) {
      return true;
    }
    return product.isInWishlist;
  }

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<ProductModel>? products,
    Set<String>? addedProductIds,
    Set<String>? removedProductIds,
    String? errorMessage,
    String? message,
  }) {
    return FavoritesState(
      status: status ?? this.status,
      products: products ?? this.products,
      addedProductIds: addedProductIds ?? this.addedProductIds,
      removedProductIds: removedProductIds ?? this.removedProductIds,
      errorMessage: errorMessage,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    addedProductIds,
    removedProductIds,
    errorMessage,
    message,
  ];
}
