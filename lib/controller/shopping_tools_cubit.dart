import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/local_storage/shopping_tools_storage.dart';
import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/utils/fcm/fcm.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Recently viewed, price watch, shopping lists and the compare tray.
/// Everything is kept on the device; live prices come from the store API.
class ShoppingToolsCubit extends Cubit<ShoppingToolsState> {
  final MockCatalogRepository _repository;

  ShoppingToolsCubit({required MockCatalogRepository repository})
    : _repository = repository,
      super(const ShoppingToolsState()) {
    _restore();
  }

  void _restore() {
    emit(
      ShoppingToolsState(
        recentlyViewed:
            ShoppingToolsStorage.readList(
              ShoppingToolsStorage.recentlyViewedKey,
            ).map(productFromSnapshot).toList(),
        priceWatches:
            ShoppingToolsStorage.readList(
              ShoppingToolsStorage.priceWatchesKey,
            ).map(_watchFromJson).toList(),
        lists:
            ShoppingToolsStorage.readList(
              ShoppingToolsStorage.shoppingListsKey,
            ).map(_listFromJson).toList(),
        compare:
            ShoppingToolsStorage.readList(
              ShoppingToolsStorage.compareKey,
            ).map(productFromSnapshot).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Recently viewed
  // ---------------------------------------------------------------------------

  Future<void> recordView(ProductModel product) async {
    if (product.id.isEmpty) return;
    final items =
        [
          product,
          ...state.recentlyViewed.where((item) => item.id != product.id),
        ].take(ShoppingToolsState.maxRecentlyViewed).toList();
    emit(state.copyWith(recentlyViewed: items));
    await ShoppingToolsStorage.writeList(
      ShoppingToolsStorage.recentlyViewedKey,
      items.map(productToSnapshot).toList(),
    );

    // Keep watched prices fresh whenever the shopper opens the product.
    if (state.isWatching(product.id)) {
      await _updateWatchedProduct(product, notify: false);
    }
  }

  Future<void> clearRecentlyViewed() async {
    emit(state.copyWith(recentlyViewed: const []));
    await ShoppingToolsStorage.writeList(
      ShoppingToolsStorage.recentlyViewedKey,
      const [],
    );
  }

  // ---------------------------------------------------------------------------
  // Price watch
  // ---------------------------------------------------------------------------

  /// Returns `true` when the product is now being watched.
  Future<bool> toggleWatch(ProductModel product) async {
    final isWatching = state.isWatching(product.id);
    final watches =
        isWatching
            ? state.priceWatches
                .where((watch) => watch.product.id != product.id)
                .toList()
            : [
              PriceWatchModel(
                product: product,
                savedPrice: product.price,
                since: DateTime.now(),
              ),
              ...state.priceWatches,
            ];
    emit(state.copyWith(priceWatches: watches));
    await _saveWatches();
    return !isWatching;
  }

  Future<void> removeWatch(String productId) async {
    emit(
      state.copyWith(
        priceWatches:
            state.priceWatches
                .where((watch) => watch.product.id != productId)
                .toList(),
      ),
    );
    await _saveWatches();
  }

  /// Re-fetches every watched product and raises a local notification the
  /// first time a product drops below the price the shopper saved.
  Future<void> refreshWatches({bool notify = true}) async {
    if (state.isRefreshingWatches || state.priceWatches.isEmpty) return;
    emit(state.copyWith(isRefreshingWatches: true));
    for (final watch in [...state.priceWatches]) {
      try {
        final fresh = await _repository.getProductById(watch.product.id);
        if (fresh != null) {
          await _updateWatchedProduct(fresh, notify: notify);
        }
      } catch (_) {
        // A product that fails to load keeps its last known price.
      }
    }
    emit(
      state.copyWith(
        isRefreshingWatches: false,
        lastWatchRefresh: DateTime.now(),
      ),
    );
  }

  Future<void> _updateWatchedProduct(
    ProductModel product, {
    required bool notify,
  }) async {
    final watches = <PriceWatchModel>[];
    for (final watch in state.priceWatches) {
      if (watch.product.id != product.id) {
        watches.add(watch);
        continue;
      }
      var updated = watch.copyWith(product: product);
      final alreadyNotified =
          watch.notifiedPrice != null &&
          product.price >= watch.notifiedPrice! - 0.0001;
      if (updated.hasDropped && !alreadyNotified) {
        if (notify) await _notifyPriceDrop(updated);
        updated = updated.copyWith(notifiedPrice: product.price);
      }
      watches.add(updated);
    }
    emit(state.copyWith(priceWatches: watches));
    await _saveWatches();
  }

  Future<void> _notifyPriceDrop(PriceWatchModel watch) async {
    final isArabic = AppStorage.lang == 'ar';
    final name = watch.product.localizedName(AppStorage.lang);
    final currency = AppStorage.currency;
    final price = watch.currentPrice.toStringAsFixed(2);
    await NotificationService().showPriceDropNotification(
      productId: watch.product.id,
      title:
          isArabic
              ? 'انخفض السعر! ${watch.dropPercent}%'
              : 'Price drop! ${watch.dropPercent}% off',
      body:
          isArabic
              ? '$name أصبح الآن بـ $price $currency'
              : '$name is now $price $currency',
    );
  }

  Future<void> _saveWatches() {
    return ShoppingToolsStorage.writeList(
      ShoppingToolsStorage.priceWatchesKey,
      state.priceWatches.map(_watchToJson).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Shopping lists
  // ---------------------------------------------------------------------------

  Future<ShoppingListModel> createList(String name) async {
    final list = ShoppingListModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    emit(state.copyWith(lists: [list, ...state.lists]));
    await _saveLists();
    return list;
  }

  Future<void> renameList(String listId, String name) async {
    await _updateList(listId, (list) => list.copyWith(name: name.trim()));
  }

  Future<void> deleteList(String listId) async {
    emit(
      state.copyWith(
        lists: state.lists.where((list) => list.id != listId).toList(),
      ),
    );
    await _saveLists();
  }

  /// Returns `true` when the product is now in the list.
  Future<bool> toggleInList(String listId, ProductModel product) async {
    final list = state.listById(listId);
    if (list == null) return false;
    final isIn = list.contains(product.id);
    await _updateList(
      listId,
      (list) => list.copyWith(
        products:
            isIn
                ? list.products.where((item) => item.id != product.id).toList()
                : [product, ...list.products],
      ),
    );
    return !isIn;
  }

  Future<void> _updateList(
    String listId,
    ShoppingListModel Function(ShoppingListModel list) update,
  ) async {
    emit(
      state.copyWith(
        lists: [
          for (final list in state.lists)
            list.id == listId ? update(list) : list,
        ],
      ),
    );
    await _saveLists();
  }

  Future<void> _saveLists() {
    return ShoppingToolsStorage.writeList(
      ShoppingToolsStorage.shoppingListsKey,
      state.lists.map(_listToJson).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Compare
  // ---------------------------------------------------------------------------

  Future<CompareResult> toggleCompare(ProductModel product) async {
    if (state.isComparing(product.id)) {
      await removeFromCompare(product.id);
      return CompareResult.removed;
    }
    if (state.compare.length >= ShoppingToolsState.maxCompare) {
      return CompareResult.full;
    }
    emit(state.copyWith(compare: [...state.compare, product]));
    await _saveCompare();
    return CompareResult.added;
  }

  Future<void> removeFromCompare(String productId) async {
    emit(
      state.copyWith(
        compare:
            state.compare.where((product) => product.id != productId).toList(),
      ),
    );
    await _saveCompare();
  }

  Future<void> clearCompare() async {
    emit(state.copyWith(compare: const []));
    await _saveCompare();
  }

  Future<void> _saveCompare() {
    return ShoppingToolsStorage.writeList(
      ShoppingToolsStorage.compareKey,
      state.compare.map(productToSnapshot).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Serialization
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _watchToJson(PriceWatchModel watch) => {
    'product': productToSnapshot(watch.product),
    'savedPrice': watch.savedPrice,
    'notifiedPrice': watch.notifiedPrice,
    'since': watch.since.toIso8601String(),
  };

  static PriceWatchModel _watchFromJson(Map<String, dynamic> json) {
    final product = Map<String, dynamic>.from(json['product'] as Map? ?? {});
    return PriceWatchModel(
      product: productFromSnapshot(product),
      savedPrice: (json['savedPrice'] as num?)?.toDouble() ?? 0,
      notifiedPrice: (json['notifiedPrice'] as num?)?.toDouble(),
      since: DateTime.tryParse('${json['since']}') ?? DateTime.now(),
    );
  }

  static Map<String, dynamic> _listToJson(ShoppingListModel list) => {
    'id': list.id,
    'name': list.name,
    'createdAt': list.createdAt.toIso8601String(),
    'products': list.products.map(productToSnapshot).toList(),
  };

  static ShoppingListModel _listFromJson(Map<String, dynamic> json) {
    final products = json['products'];
    return ShoppingListModel(
      id: '${json['id']}',
      name: '${json['name'] ?? ''}',
      createdAt: DateTime.tryParse('${json['createdAt']}') ?? DateTime.now(),
      products:
          products is List
              ? products
                  .whereType<Map>()
                  .map((item) => productFromSnapshot(Map.from(item)))
                  .toList()
              : const [],
    );
  }
}
