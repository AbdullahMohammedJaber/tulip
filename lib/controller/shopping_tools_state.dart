import 'package:tulip/core/models/product_model.dart';
import 'package:equatable/equatable.dart';

/// A product the shopper asked to be told about when its price falls below
/// the price they saw when they started watching.
class PriceWatchModel extends Equatable {
  final ProductModel product;
  final double savedPrice;
  final double? notifiedPrice;
  final DateTime since;

  const PriceWatchModel({
    required this.product,
    required this.savedPrice,
    required this.since,
    this.notifiedPrice,
  });

  double get currentPrice => product.price;

  bool get hasDropped => currentPrice < savedPrice - 0.0001;

  bool get hasRisen => currentPrice > savedPrice + 0.0001;

  double get difference => savedPrice - currentPrice;

  int get dropPercent {
    if (!hasDropped || savedPrice <= 0) return 0;
    return ((difference / savedPrice) * 100).round();
  }

  PriceWatchModel copyWith({ProductModel? product, double? notifiedPrice}) {
    return PriceWatchModel(
      product: product ?? this.product,
      savedPrice: savedPrice,
      since: since,
      notifiedPrice: notifiedPrice ?? this.notifiedPrice,
    );
  }

  @override
  List<Object?> get props => [product, savedPrice, notifiedPrice, since];
}

/// A named, user-made collection of products ("Back to school", "Ramadan").
class ShoppingListModel extends Equatable {
  final String id;
  final String name;
  final List<ProductModel> products;
  final DateTime createdAt;

  const ShoppingListModel({
    required this.id,
    required this.name,
    required this.createdAt,
    this.products = const [],
  });

  bool contains(String productId) =>
      products.any((product) => product.id == productId);

  double get estimatedTotal =>
      products.fold(0, (total, product) => total + product.price);

  ShoppingListModel copyWith({String? name, List<ProductModel>? products}) {
    return ShoppingListModel(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      products: products ?? this.products,
    );
  }

  @override
  List<Object?> get props => [id, name, products, createdAt];
}

enum CompareResult { added, removed, full }

class ShoppingToolsState extends Equatable {
  static const int maxRecentlyViewed = 20;
  static const int maxCompare = 3;

  final List<ProductModel> recentlyViewed;
  final List<PriceWatchModel> priceWatches;
  final List<ShoppingListModel> lists;
  final List<ProductModel> compare;
  final bool isRefreshingWatches;
  final DateTime? lastWatchRefresh;

  const ShoppingToolsState({
    this.recentlyViewed = const [],
    this.priceWatches = const [],
    this.lists = const [],
    this.compare = const [],
    this.isRefreshingWatches = false,
    this.lastWatchRefresh,
  });

  bool isWatching(String productId) =>
      priceWatches.any((watch) => watch.product.id == productId);

  bool isComparing(String productId) =>
      compare.any((product) => product.id == productId);

  bool isInAnyList(String productId) =>
      lists.any((list) => list.contains(productId));

  List<PriceWatchModel> get droppedWatches =>
      priceWatches.where((watch) => watch.hasDropped).toList();

  ShoppingListModel? listById(String id) {
    for (final list in lists) {
      if (list.id == id) return list;
    }
    return null;
  }

  ShoppingToolsState copyWith({
    List<ProductModel>? recentlyViewed,
    List<PriceWatchModel>? priceWatches,
    List<ShoppingListModel>? lists,
    List<ProductModel>? compare,
    bool? isRefreshingWatches,
    DateTime? lastWatchRefresh,
  }) {
    return ShoppingToolsState(
      recentlyViewed: recentlyViewed ?? this.recentlyViewed,
      priceWatches: priceWatches ?? this.priceWatches,
      lists: lists ?? this.lists,
      compare: compare ?? this.compare,
      isRefreshingWatches: isRefreshingWatches ?? this.isRefreshingWatches,
      lastWatchRefresh: lastWatchRefresh ?? this.lastWatchRefresh,
    );
  }

  @override
  List<Object?> get props => [
    recentlyViewed,
    priceWatches,
    lists,
    compare,
    isRefreshingWatches,
    lastWatchRefresh,
  ];
}
