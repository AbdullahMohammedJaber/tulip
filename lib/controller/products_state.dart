import 'package:tulip/core/models/product_model.dart';
import 'package:equatable/equatable.dart';

enum ProductsStatus { initial, loading, success, failure }

class ProductsState extends Equatable {
  final ProductsStatus status;
  final List<ProductModel> products;
  final String query;
  final String? categoryId;
  final String? branchId;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final int pageNumber;
  final int totalCount;
  final bool hasNextPage;
  final bool loadingMore;
  final String? errorMessage;

  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const [],
    this.query = '',
    this.categoryId,
    this.branchId,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.pageNumber = 1,
    this.totalCount = 0,
    this.hasNextPage = false,
    this.loadingMore = false,
    this.errorMessage,
  });

  bool get hasActiveFilters =>
      (categoryId?.trim().isNotEmpty ?? false) ||
      (branchId?.trim().isNotEmpty ?? false) ||
      minPrice != null ||
      maxPrice != null ||
      minRating != null;

  ProductsState copyWith({
    ProductsStatus? status,
    List<ProductModel>? products,
    String? query,
    String? categoryId,
    String? branchId,
    bool clearCategory = false,
    bool clearBranch = false,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
    bool clearMinRating = false,
    int? pageNumber,
    int? totalCount,
    bool? hasNextPage,
    bool? loadingMore,
    String? errorMessage,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      query: query ?? this.query,
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      branchId: clearBranch ? null : branchId ?? this.branchId,
      minPrice: clearMinPrice ? null : minPrice ?? this.minPrice,
      maxPrice: clearMaxPrice ? null : maxPrice ?? this.maxPrice,
      minRating: clearMinRating ? null : minRating ?? this.minRating,
      pageNumber: pageNumber ?? this.pageNumber,
      totalCount: totalCount ?? this.totalCount,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    query,
    categoryId,
    branchId,
    minPrice,
    maxPrice,
    minRating,
    pageNumber,
    totalCount,
    hasNextPage,
    loadingMore,
    errorMessage,
  ];
}
