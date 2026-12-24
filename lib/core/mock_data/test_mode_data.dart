import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/core/models/cart_item_model.dart';
import 'package:tulip/core/models/order_model.dart';
import 'package:tulip/core/models/product_model.dart';

/// Screenshot data used when `testMode` is enabled in
/// [ApiService](../server/servise.dart). Reuses the real-looking product
/// catalog from [MockCatalogRepository] so every screen (Home, Cart,
/// Favorites, Orders) shows 3 populated items instead of empty states.
class TestModeData {
  TestModeData._();

  static List<ProductModel> get products =>
      MockCatalogRepository.products.take(3).toList();

  static List<CartItemModel> get cartItems => [
    for (final product in products)
      CartItemModel(product: product, quantity: 1),
  ];

  static List<ProductModel> get wishlistProducts => products;

  static List<CartItemModel> get orderPreviewItems {
    final previewProducts = MockCatalogRepository.products.take(4).toList();
    return [
      for (var i = 0; i < previewProducts.length; i++)
        CartItemModel(product: previewProducts[i], quantity: i.isEven ? 1 : 2),
    ];
  }

  static List<OrderModel> get orders {
    final statuses = [
      OrderStatus.delivered,
      OrderStatus.shipped,
      OrderStatus.pending,
    ];
    return List.generate(products.length, (index) {
      final product = products[index];
      final item = CartItemModel(product: product, quantity: 1);
      return OrderModel(
        id: 'ORD-100${index + 1}',
        numericId: 1001 + index,
        createdAt: DateTime.now().subtract(Duration(days: index)),
        items: [item],
        itemsCount: item.quantity,
        subtotal: product.price,
        shipping: 10,
        discount: 0,
        total: product.price + 10,
        status: statuses[index % statuses.length],
      );
    });
  }
}
