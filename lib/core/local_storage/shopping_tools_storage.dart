import 'package:get_storage/get_storage.dart';
import 'package:tulip/core/models/product_model.dart';

/// On-device persistence for the smart shopping tools (recently viewed,
/// price watch, shopping lists, compare tray). Products are stored as small
/// snapshots; screens re-fetch full details from the API when they need them.
class ShoppingToolsStorage {
  ShoppingToolsStorage._();

  static final GetStorage _box = GetStorage();

  static const String recentlyViewedKey = 'tools_recently_viewed';
  static const String priceWatchesKey = 'tools_price_watches';
  static const String shoppingListsKey = 'tools_shopping_lists';
  static const String compareKey = 'tools_compare';

  static List<Map<String, dynamic>> readList(String key) {
    final value = _box.read(key);
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> writeList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    await _box.write(key, items);
  }
}

Map<String, dynamic> productToSnapshot(ProductModel product) {
  return {
    'id': product.id,
    'name': product.name,
    'nameAr': product.nameAr,
    'price': product.price,
    'oldPrice': product.oldPrice,
    'image': product.imageAsset,
    'categoryId': product.categoryId,
    'categoryName': product.categoryName,
    'brandName': product.brandName,
    'rating': product.rating,
    'reviewCount': product.reviewCount,
    'stock': product.stock,
  };
}

ProductModel productFromSnapshot(Map<String, dynamic> json) {
  double readDouble(String key) {
    final value = json[key];
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  final oldPrice = json['oldPrice'];
  return ProductModel(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    nameAr: '${json['nameAr'] ?? json['name'] ?? ''}',
    description: '',
    descriptionAr: '',
    price: readDouble('price'),
    oldPrice: oldPrice is num ? oldPrice.toDouble() : null,
    imageAsset: '${json['image'] ?? 'assets/test/product.png'}',
    categoryId: '${json['categoryId'] ?? ''}',
    categoryName: '${json['categoryName'] ?? ''}',
    brandName: '${json['brandName'] ?? ''}',
    rating: readDouble('rating'),
    reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    stock: (json['stock'] as num?)?.toInt() ?? 0,
  );
}
