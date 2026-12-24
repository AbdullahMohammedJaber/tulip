import 'package:tulip/core/mock_data/test_mode_data.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/controller/favorites_state.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final HttpClient _httpClient;

  FavoritesCubit({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient(),
      super(const FavoritesState());

  Future<void> loadWishlist() async {
    emit(state.copyWith(status: FavoritesStatus.loading));

    if (testMode) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      emit(
        state.copyWith(
          status: FavoritesStatus.success,
          products: TestModeData.wishlistProducts,
          addedProductIds: const {},
          removedProductIds: const {},
        ),
      );
      return;
    }

    final result = await _httpClient.request<List<ProductModel>>(
      path: ApiService.wishlist,
      method: RequestMethode.GET.name,
      queryParameters: const {'PageNumber': 1},
      converter: (json) {
        final items = json is Map ? json['items'] : json;
        if (items is! List) return <ProductModel>[];
        return items
            .whereType<Map>()
            .map((item) => ProductModel.fromWishlistJson(Map.from(item)))
            .toList();
      },
    );

    result.handle(
      onSuccess: (products) {
        emit(
          state.copyWith(
            status: FavoritesStatus.success,
            products: products,
            addedProductIds: const {},
            removedProductIds: const {},
          ),
        );
      },
      onFailed: (message) {
        emit(
          state.copyWith(
            status: FavoritesStatus.failure,
            errorMessage: message,
          ),
        );
      },
      onNoInternet: () {
        emit(
          state.copyWith(
            status: FavoritesStatus.failure,
            errorMessage: 'No Internet Connection',
          ),
        );
      },
    );
  }

  Future<void> toggleFavorite(ProductModel product) async {
    final isFavorite = state.isFavoriteProduct(product);
    if (isFavorite) {
      if (testMode) {
        emit(
          state.copyWith(
            products:
                state.products.where((item) => item.id != product.id).toList(),
            addedProductIds:
                state.addedProductIds
                    .where((productId) => productId != product.id)
                    .toSet(),
            removedProductIds: {...state.removedProductIds, product.id},
            message: 'favorite_removed',
          ),
        );
        return;
      }

      final result = await _httpClient.request<Map<String, dynamic>>(
        path: ApiService.wishlistRemove,
        method: RequestMethode.POST.name,
        queryParameters: {'productId': product.id},
      );
      result.handle(
        onSuccess: (_) {
          emit(
            state.copyWith(
              products:
                  state.products
                      .where((item) => item.id != product.id)
                      .toList(),
              addedProductIds:
                  state.addedProductIds
                      .where((productId) => productId != product.id)
                      .toSet(),
              removedProductIds: {...state.removedProductIds, product.id},
              message: 'favorite_removed',
            ),
          );
        },
        onFailed: (message) => emit(state.copyWith(errorMessage: message)),
        onNoInternet:
            () => emit(state.copyWith(errorMessage: 'No Internet Connection')),
      );
      return;
    }

    if (testMode) {
      emit(
        state.copyWith(
          products: [...state.products, product],
          addedProductIds: {...state.addedProductIds, product.id},
          removedProductIds:
              state.removedProductIds
                  .where((productId) => productId != product.id)
                  .toSet(),
          message: 'favorite_added',
        ),
      );
      return;
    }

    final result = await _httpClient.request<Map<String, dynamic>>(
      path: ApiService.wishlistAdd,
      method: RequestMethode.POST.name,
      queryParameters: {'productId': product.id},
    );
    result.handle(
      onSuccess: (_) {
        emit(
          state.copyWith(
            products: [...state.products, product],
            addedProductIds: {...state.addedProductIds, product.id},
            removedProductIds:
                state.removedProductIds
                    .where((productId) => productId != product.id)
                    .toSet(),
            message: 'favorite_added',
          ),
        );
      },
      onFailed: (message) => emit(state.copyWith(errorMessage: message)),
      onNoInternet:
          () => emit(state.copyWith(errorMessage: 'No Internet Connection')),
    );
  }
}
