import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:equatable/equatable.dart';

class CartItemModel extends Equatable {
  final String id;
  final String? productVariantId;
  final String? variantDescription;
  final ProductModel product;
  final int quantity;
  final double? totalItemPrice;

  const CartItemModel({
    this.id = '',
    this.productVariantId,
    this.variantDescription,
    required this.product,
    required this.quantity,
    this.totalItemPrice,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final nameEn = _readString(json, ['product_Name_En', 'productName']);
    final nameAr = _readString(json, ['product_Name_Ar'], fallback: nameEn);
    final price = _readDouble(json, ['price', 'final_Unit_Price', 'unitPrice']);
    final originalPrice = _readNullableDouble(json, [
      'original_Price',
      'unit_Price',
    ]);
    final isOutOfStock = _readBool(json, ['is_Out_Of_Stock']);
    final availableQuantity = _readInt(json, ['available_Quantity']);
    return CartItemModel(
      id: _readString(json, ['id']),
      productVariantId: _readNullableString(json, [
        'variant_Id',
        'productVariantId',
      ]),
      variantDescription: _readNullableString(json, ['variantDescription']),
      product: ProductModel(
        id: _readString(json, ['product_Id', 'productId']),
        name: nameEn,
        nameAr: nameAr,
        description: '',
        descriptionAr: '',
        price: price,
        oldPrice:
            originalPrice != null && originalPrice > price
                ? originalPrice
                : null,
        discountPercentage: _readDouble(json, ['discount_Percentage']),
        imageAsset: ApiService.resolveImageUrl(
          _readString(json, [
            'image',
            'productImageUrl',
            'primaryImage',
          ], fallback: 'assets/test/product.png'),
        ),
        categoryId: '',
        rating: 0,
        stock:
            isOutOfStock
                ? 0
                : (availableQuantity > 0 ? availableQuantity : 999999),
        isInCart: true,
      ),
      quantity: _readInt(json, ['quantity']),
      totalItemPrice: _readNullableDouble(json, ['total', 'totalItemPrice']),
    );
  }

  String get operationId => id.trim().isNotEmpty ? id : product.id;

  double get totalPrice => totalItemPrice ?? product.price * quantity;

  CartItemModel copyWith({ProductModel? product, int? quantity}) {
    return CartItemModel(
      id: id,
      productVariantId: productVariantId,
      variantDescription: variantDescription,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      totalItemPrice: totalItemPrice,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productVariantId,
    variantDescription,
    product,
    quantity,
    totalItemPrice,
  ];
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  return _readNullableString(json, keys) ?? fallback;
}

String? _readNullableString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return null;
}

double _readDouble(
  Map<String, dynamic> json,
  List<String> keys, {
  double fallback = 0,
}) {
  return _readNullableDouble(json, keys) ?? fallback;
}

double? _readNullableDouble(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

int _readInt(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
  }
  return 0;
}

bool _readBool(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (['true', '1', 'yes'].contains(normalized)) return true;
      if (['false', '0', 'no'].contains(normalized)) return false;
    }
  }
  return false;
}
