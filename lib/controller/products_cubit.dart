import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/controller/products_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final MockCatalogRepository repository;

  ProductsCubit({required this.repository}) : super(const ProductsState());

  Future<void> loadAllProducts({String? query}) async {
    emit(
      state.copyWith(
        status: ProductsStatus.loading,
        products: const [],
        query: query?.trim() ?? '',
        clearCategory: true,
        clearBranch: true,
        clearMinPrice: true,
        clearMaxPrice: true,
        clearMinRating: true,
        pageNumber: 1,
        totalCount: 0,
        hasNextPage: false,
        loadingMore: false,
      ),
    );
    await loadProducts();
  }

  Future<void> loadCategoryProducts(String categoryId, {String? query}) async {
    final normalizedCategoryId = categoryId.trim();
    emit(
      state.copyWith(
        status: ProductsStatus.loading,
        products: const [],
        query: query?.trim() ?? '',
        categoryId: normalizedCategoryId,
        clearBranch: true,
        clearMinPrice: true,
        clearMaxPrice: true,
        clearMinRating: true,
        pageNumber: 1,
        totalCount: 0,
        hasNextPage: false,
        loadingMore: false,
      ),
    );
    await loadProducts();
  }

  Future<void> loadProducts() async {
    emit(state.copyWith(status: ProductsStatus.loading, pageNumber: 1));
    try {
      final results = await repository.getProducts(
        pageNumber: 1,
        query: state.query,
        categoryId: state.categoryId,
        branchId: state.branchId,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        minRating: state.minRating,
      );
      emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: results.items,
          pageNumber: results.pageNumber,
          totalCount: results.totalCount,
          hasNextPage: results.hasNextPage,
          loadingMore: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProductsStatus.failure,
          errorMessage: 'unable_to_load_products',
        ),
      );
    }
  }

  Future<void> search(String query) async {
    emit(state.copyWith(query: query.trim()));
    await loadProducts();
  }

  Future<void> applyFilters({
    String? categoryId,
    String? branchId,
    String? query,
    double? minPrice,
    double? maxPrice,
    double? minRating,
  }) async {
    emit(
      state.copyWith(
        query: query?.trim() ?? state.query,
        categoryId: categoryId,
        clearCategory: categoryId == null,
        branchId: branchId,
        clearBranch: branchId == null,
        minPrice: minPrice,
        clearMinPrice: minPrice == null,
        maxPrice: maxPrice,
        clearMaxPrice: maxPrice == null,
        minRating: minRating,
        clearMinRating: minRating == null,
      ),
    );
    await loadProducts();
  }

  Future<void> clearFilters() async {
    emit(
      state.copyWith(
        status: ProductsStatus.initial,
        products: const [],
        query: '',
        clearCategory: true,
        clearBranch: true,
        clearMinPrice: true,
        clearMaxPrice: true,
        clearMinRating: true,
      ),
    );
    await loadProducts();
  }

  void resetFilters() {
    emit(
      state.copyWith(
        status: ProductsStatus.initial,
        products: const [],
        query: '',
        clearCategory: true,
        clearBranch: true,
        clearMinPrice: true,
        clearMaxPrice: true,
        clearMinRating: true,
        pageNumber: 1,
        totalCount: 0,
        hasNextPage: false,
        loadingMore: false,
      ),
    );
  }

  Future<void> loadNextPage() async {
    if (state.loadingMore || !state.hasNextPage) return;

    emit(state.copyWith(loadingMore: true));
    try {
      final results = await repository.getProducts(
        pageNumber: state.pageNumber + 1,
        query: state.query,
        categoryId: state.categoryId,
        branchId: state.branchId,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        minRating: state.minRating,
      );

      emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: [...state.products, ...results.items],
          pageNumber: results.pageNumber,
          totalCount: results.totalCount,
          hasNextPage: results.hasNextPage,
          loadingMore: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: 'unable_to_load_products',
        ),
      );
    }
  }
}
