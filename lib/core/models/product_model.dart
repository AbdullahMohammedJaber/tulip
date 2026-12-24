import 'package:tulip/core/server/servise.dart';
import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  final String id;
  final String slug;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final double price;
  final double? oldPrice;
  final double discountPercentage;
  final String imageAsset;
  final String categoryId;
  final String categoryName;
  final String brandName;
  final double rating;
  final int reviewCount;
  final int stock;
  final bool isPopular;
  final bool isBestSeller;
  final List<String> imageUrls;
  final List<ProductVariantModel> variants;
  final ProductVariantModel? defaultVariant;
  final List<ProductAttributeModel> attributes;
  final List<ProductBranchStockModel> branchStock;
  final List<ProductDiscountModel> discounts;
  final DateTime? createdAt;
  final bool isInCart;
  final bool isInWishlist;

  const ProductModel({
    required this.id,
    this.slug = '',
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.price,
    this.oldPrice,
    this.discountPercentage = 0,
    required this.imageAsset,
    required this.categoryId,
    this.categoryName = '',
    this.brandName = '',
    required this.rating,
    this.reviewCount = 0,
    required this.stock,
    this.isPopular = false,
    this.isBestSeller = false,
    this.imageUrls = const [],
    this.variants = const [],
    this.defaultVariant,
    this.attributes = const [],
    this.branchStock = const [],
    this.discounts = const [],
    this.createdAt,
    this.isInCart = false,
    this.isInWishlist = false,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final arTranslation = _readTranslation(json, 'ar');
    final enTranslation = _readTranslation(json, 'en');
    final name = _readString(json, ['name', 'title', 'productName']);
    final nameEn = _readString(json, ['name_En', 'nameEn'], fallback: name);
    final nameAr = _readString(json, ['name_Ar', 'nameAr'], fallback: name);
    final description = _readString(json, ['description', 'details']);
    final descriptionEn = _readString(json, [
      'description_En',
      'descriptionEn',
    ], fallback: description);
    final descriptionAr = _readString(json, [
      'description_Ar',
      'descriptionAr',
    ], fallback: description);
    // The list endpoint returns the discounted price under `price` and the
    // pre-discount price under `originalPrice`. The detail endpoint flips
    // this: `price` is the base price and `discountedPrice` is the actual
    // selling price. Prefer `discountedPrice` when present so both shapes
    // resolve to the correct selling price.
    final hasDiscountedPrice = json['discountedPrice'] != null;
    final price =
        hasDiscountedPrice
            ? _readDouble(json, ['discountedPrice'])
            : _readDouble(json, [
              'price',
              'sellingPrice',
              'salePrice',
              'finalPrice',
            ]);
    final oldPrice =
        hasDiscountedPrice
            ? _readNullableDouble(json, ['price'])
            : _readNullableDouble(json, [
              'oldPrice',
              'originalPrice',
              'discountPrice',
            ]);
    final imageUrls = _readImages(json);
    final variants = _readVariants(json);
    // The detail endpoint may omit top-level pricing entirely (pricing lives
    // only on each variant, with no default variant pre-selected). Fall back
    // to the cheapest variant's price so the product still shows a price
    // before the user picks one.
    final cheapestVariant =
        price <= 0 && variants.isNotEmpty
            ? variants.reduce((a, b) => a.price <= b.price ? a : b)
            : null;
    final effectivePrice = cheapestVariant?.price ?? price;
    final effectiveOldPrice =
        cheapestVariant != null
            ? (cheapestVariant.hasDiscount
                ? cheapestVariant.originalPrice
                : null)
            : oldPrice;
    final branchStock = _readBranchStock(json, variants);
    final stock = _readStock(json, variants, branchStock);
    final defaultVariantJson = json['defaultVariant'];
    final defaultVariant =
        defaultVariantJson is Map
            ? ProductVariantModel.fromJson(
              Map<String, dynamic>.from(defaultVariantJson),
            )
            : null;
    final attributes = _readAttributes(
      json,
      fallback: defaultVariant?.attributes,
    );
    final createdAt = DateTime.tryParse(_readString(json, ['createdAt']));

    return ProductModel(
      id: _readString(json, ['id', 'productId']),
      slug: _readString(json, ['slug']),
      name: _readString(enTranslation, ['name'], fallback: nameEn),
      nameAr: _readString(arTranslation, ['name'], fallback: nameAr),
      description: _readString(enTranslation, [
        'description',
      ], fallback: descriptionEn),
      descriptionAr: _readString(arTranslation, [
        'description',
      ], fallback: descriptionAr),
      price: effectivePrice,
      oldPrice:
          effectiveOldPrice != null && effectiveOldPrice > effectivePrice
              ? effectiveOldPrice
              : null,
      discountPercentage: _readDouble(json, ['discountPercentage']),
      imageAsset: ApiService.resolveImageUrl(
        _readString(
          json,
          [
            'primaryImageUrl',
            'primaryImage',
            'imageUrl',
            'image',
            'mainImage',
            'thumbnailUrl',
          ],
          fallback:
              imageUrls.isNotEmpty
                  ? imageUrls.first
                  : 'assets/test/product.png',
        ),
      ),
      categoryId: _readString(json, ['categoryId', 'categoryID']),
      categoryName: _readString(json, ['categoryName']),
      brandName: _readString(json, ['brandName']),
      rating: _readDouble(json, [
        'averageRating',
        'rating',
        'rate',
      ], fallback: 0),
      reviewCount: _readInt(json, ['reviewCount']),
      stock: _readBool(json, ['inStock']) && stock == 0 ? 1 : stock,
      isPopular: _readBool(json, ['isPopular', 'isFeatured']),
      isBestSeller: _readBool(json, ['isBestSeller']),
      imageUrls: imageUrls,
      variants: variants,
      defaultVariant: defaultVariant,
      attributes: attributes,
      branchStock: branchStock,
      discounts: _readDiscounts(json),
      createdAt: createdAt,
      isInCart: _readBool(json, ['isInCart']),
      isInWishlist: _readBool(json, ['isInWishlist']),
    );
  }

  factory ProductModel.fromWishlistJson(Map<String, dynamic> json) {
    final nameEn = _readString(json, ['name_En', 'productName', 'name']);
    final nameAr = _readString(json, ['name_Ar'], fallback: nameEn);
    return ProductModel(
      id: _readString(json, ['product_Id', 'productId', 'id']),
      name: nameEn,
      nameAr: nameAr,
      description: '',
      descriptionAr: '',
      price: _readDouble(json, ['starting_Price', 'price']),
      imageAsset: ApiService.resolveImageUrl(
        _readString(json, [
          'primary_Image',
          'productImageUrl',
          'primaryImageUrl',
          'primaryImage',
          'imageUrl',
        ], fallback: 'assets/test/product.png'),
      ),
      categoryId: '',
      rating: 0,
      stock: _readBool(json, ['is_In_Stock', 'isAvailable']) ? 1 : 0,
      isInCart: _readBool(json, ['isInCart']),
      isInWishlist: json['isInWishlist'] != false,
    );
  }

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  bool get hasNetworkImage => imageAsset.startsWith('http');

  String get categoryLabel =>
      categoryName.trim().isNotEmpty ? categoryName : categoryId;

  String localizedName(String languageCode) {
    return languageCode == 'ar' ? nameAr : name;
  }

  String localizedDescription(String languageCode) {
    return languageCode == 'ar' ? descriptionAr : description;
  }

  ProductModel copyForImage(String imageUrl) {
    return ProductModel(
      id: id,
      slug: slug,
      name: name,
      nameAr: nameAr,
      description: description,
      descriptionAr: descriptionAr,
      price: price,
      oldPrice: oldPrice,
      discountPercentage: discountPercentage,
      imageAsset: imageUrl,
      categoryId: categoryId,
      categoryName: categoryName,
      brandName: brandName,
      rating: rating,
      reviewCount: reviewCount,
      stock: stock,
      isPopular: isPopular,
      isBestSeller: isBestSeller,
      imageUrls: imageUrls,
      variants: variants,
      defaultVariant: defaultVariant,
      attributes: attributes,
      branchStock: branchStock,
      discounts: discounts,
      createdAt: createdAt,
      isInCart: isInCart,
      isInWishlist: isInWishlist,
    );
  }

  ProductModel copyForVariant(ProductVariantModel variant) {
    return ProductModel(
      id: id,
      slug: slug,
      name: name,
      nameAr: nameAr,
      description: description,
      descriptionAr: descriptionAr,
      price: variant.price,
      oldPrice: variant.hasDiscount ? variant.originalPrice : null,
      discountPercentage: discountPercentage,
      imageAsset: imageAsset,
      categoryId: categoryId,
      categoryName: categoryName,
      brandName: brandName,
      rating: rating,
      reviewCount: reviewCount,
      stock: variant.stock,
      isPopular: isPopular,
      isBestSeller: isBestSeller,
      imageUrls: imageUrls,
      variants: variants,
      defaultVariant: variant,
      attributes: attributes,
      branchStock: branchStock,
      discounts: discounts,
      createdAt: createdAt,
      isInCart: isInCart,
      isInWishlist: isInWishlist,
    );
  }

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  @override
  List<Object?> get props => [
    id,
    slug,
    name,
    nameAr,
    description,
    descriptionAr,
    price,
    oldPrice,
    discountPercentage,
    imageAsset,
    categoryId,
    categoryName,
    brandName,
    rating,
    reviewCount,
    stock,
    isPopular,
    isBestSeller,
    imageUrls,
    variants,
    defaultVariant,
    attributes,
    branchStock,
    discounts,
    createdAt,
    isInCart,
    isInWishlist,
  ];
}

Map<String, dynamic> _readTranslation(
  Map<String, dynamic> json,
  String languageCode,
) {
  final translations = json['translations'];
  if (translations is! List) return const {};
  for (final item in translations.whereType<Map>()) {
    final map = Map<String, dynamic>.from(item);
    if (_readString(map, ['languageCode']).toLowerCase() ==
        languageCode.toLowerCase()) {
      return map;
    }
  }
  return const {};
}

List<String> _readImages(Map<String, dynamic> json) {
  final images = json['images'];
  if (images is List) {
    final imageMaps =
        images
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
    final primaryImages = imageMaps
        .where((item) => _readBool(item, ['isPrimary', 'is_Primary']))
        .map((item) => _readString(item, ['imageUrl', 'image', 'url', 'path']))
        .where((url) => url.isNotEmpty);
    final otherImages = imageMaps
        .where((item) => !_readBool(item, ['isPrimary', 'is_Primary']))
        .map((item) => _readString(item, ['imageUrl', 'image', 'url', 'path']))
        .where((url) => url.isNotEmpty);
    final urls =
        [
          ...primaryImages,
          ...otherImages,
        ].map(ApiService.resolveImageUrl).toList();
    if (urls.isNotEmpty) return urls;
  }
  final primary = _readString(json, [
    'primaryImageUrl',
    'primaryImage',
    'imageUrl',
  ]);
  return primary.isEmpty ? const [] : [ApiService.resolveImageUrl(primary)];
}

List<ProductVariantModel> _readVariants(Map<String, dynamic> json) {
  final variants = json['variants'];
  if (variants is! List) return const [];
  return variants
      .whereType<Map>()
      .map(
        (item) => ProductVariantModel.fromJson(Map<String, dynamic>.from(item)),
      )
      .toList();
}

List<ProductAttributeModel> _readAttributes(
  Map<String, dynamic> json, {
  List<ProductAttributeModel>? fallback,
}) {
  final attributes = json['attributes'];
  if (attributes is! List) return fallback ?? const [];
  final result =
      attributes
          .whereType<Map>()
          .map(
            (item) =>
                ProductAttributeModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
  return result.isNotEmpty ? result : (fallback ?? const []);
}

List<ProductDiscountModel> _readDiscounts(Map<String, dynamic> json) {
  final discounts = json['discounts'] ?? json['activeDiscounts'];
  if (discounts is! List) return const [];
  return discounts
      .whereType<Map>()
      .map(
        (item) =>
            ProductDiscountModel.fromJson(Map<String, dynamic>.from(item)),
      )
      .toList();
}

List<ProductBranchStockModel> _readBranchStock(
  Map<String, dynamic> json,
  List<ProductVariantModel> variants,
) {
  final branchStock = json['branchStock'];
  if (branchStock is List) {
    return _mergeBranchStocks(branchStock.whereType<Map>());
  }

  final variantsJson = json['variants'];
  if (variantsJson is! List) return const [];

  final allStocks =
      variantsJson
          .whereType<Map>()
          .expand(
            (variant) =>
                variant['stocks'] is List
                    ? variant['stocks'] as List
                    : const [],
          )
          .whereType<Map>();
  return _mergeBranchStocks(allStocks);
}

List<ProductBranchStockModel> _mergeBranchStocks(Iterable<Map> rawStocks) {
  final stocksByBranch = <String, ProductBranchStockModel>{};
  for (final stock in rawStocks) {
    final stockMap = Map<String, dynamic>.from(stock);
    final branchId = _readString(stockMap, ['branchId']);
    final rawBranchName = _readString(stockMap, ['branchName']);
    final branchKey = branchId.isNotEmpty ? branchId : rawBranchName;
    if (branchKey.isEmpty) continue;
    final branchName =
        rawBranchName.isNotEmpty
            ? rawBranchName
            : 'Branch ${branchId.isNotEmpty ? branchId : ''}'.trim();
    final quantity = _readInt(stockMap, ['availableQuantity', 'quantity']);
    final existing = stocksByBranch[branchKey];
    stocksByBranch[branchKey] = ProductBranchStockModel(
      branchName: branchName,
      availableQuantity: (existing?.availableQuantity ?? 0) + quantity,
    );
  }
  return stocksByBranch.values.toList();
}

int _readStock(
  Map<String, dynamic> json,
  List<ProductVariantModel> variants,
  List<ProductBranchStockModel> branchStock,
) {
  final stock = _readInt(json, [
    'totalStock',
    'stock',
    'quantity',
    'availableQuantity',
  ]);
  if (stock > 0) return stock;

  final branchTotal = branchStock.fold<int>(
    0,
    (sum, item) => sum + item.availableQuantity,
  );
  if (branchTotal > 0) return branchTotal;

  return variants.fold<int>(0, (sum, item) => sum + item.stock);
}

class ProductVariantModel extends Equatable {
  final String id;
  final String productId;
  final String productName;
  final String name;
  final String sku;
  final String barcode;
  final String barcodeImagePath;
  final String qrCodeValue;
  final String qrCodeImagePath;
  final double price;
  final double? originalPrice;
  final double cost;
  final bool isActive;
  final bool inStock;
  final int stock;
  final List<ProductVariantStockModel> stocks;
  final List<ProductAttributeModel> attributes;

  const ProductVariantModel({
    required this.id,
    this.productId = '',
    this.productName = '',
    required this.name,
    required this.sku,
    this.barcode = '',
    this.barcodeImagePath = '',
    this.qrCodeValue = '',
    this.qrCodeImagePath = '',
    required this.price,
    this.originalPrice,
    this.cost = 0,
    this.isActive = true,
    this.inStock = true,
    required this.stock,
    this.stocks = const [],
    this.attributes = const [],
  });

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    final attributes = _readAttributes(json);
    final attributeLabel = attributes
        .map((item) => item.value)
        .where((value) => value.isNotEmpty)
        .join(' / ');
    final stocksJson = json['stocks'];
    final stocks =
        stocksJson is List
            ? stocksJson
                .whereType<Map>()
                .map(
                  (item) => ProductVariantStockModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
            : const <ProductVariantStockModel>[];
    final stocksTotal = stocks.fold<int>(
      0,
      (sum, item) => sum + item.availableQuantity,
    );
    return ProductVariantModel(
      id: _readString(json, ['id', 'variantId', 'productVariantId']),
      productId: _readString(json, ['productId']),
      productName: _readString(json, ['productName']),
      name:
          attributeLabel.isNotEmpty
              ? attributeLabel
              : _readString(json, ['name', 'variantName'], fallback: 'Variant'),
      sku: _readString(json, ['sku']),
      barcode: _readString(json, ['barcode']),
      barcodeImagePath: _readString(json, ['barcodeImagePath']),
      qrCodeValue: _readString(json, ['qrCodeValue']),
      qrCodeImagePath: _readString(json, ['qrCodeImagePath']),
      price: _readDouble(json, ['price', 'salePrice', 'finalPrice']),
      originalPrice: _readNullableDouble(json, ['originalPrice']),
      cost: _readDouble(json, ['cost']),
      isActive: json['isActive'] == null || _readBool(json, ['isActive']),
      inStock: json['inStock'] == null || _readBool(json, ['inStock']),
      stock:
          stocks.isNotEmpty
              ? stocksTotal
              : _readInt(json, ['stock', 'quantity', 'availableQuantity']),
      stocks: stocks,
      attributes: attributes,
    );
  }

  String get label => sku.isEmpty ? name : '$name - $sku';

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    name,
    sku,
    barcode,
    barcodeImagePath,
    qrCodeValue,
    qrCodeImagePath,
    price,
    originalPrice,
    cost,
    isActive,
    inStock,
    stock,
    stocks,
    attributes,
  ];
}

class ProductVariantStockModel extends Equatable {
  final String branchId;
  final String branchName;
  final int quantity;
  final int reservedQuantity;
  final int availableQuantity;

  const ProductVariantStockModel({
    this.branchId = '',
    required this.branchName,
    this.quantity = 0,
    this.reservedQuantity = 0,
    required this.availableQuantity,
  });

  factory ProductVariantStockModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantStockModel(
      branchId: _readString(json, ['branchId']),
      branchName: _readString(json, ['branchName'], fallback: 'Branch'),
      quantity: _readInt(json, ['quantity']),
      reservedQuantity: _readInt(json, ['reservedQuantity']),
      availableQuantity: _readInt(json, ['availableQuantity', 'quantity']),
    );
  }

  @override
  List<Object?> get props => [
    branchId,
    branchName,
    quantity,
    reservedQuantity,
    availableQuantity,
  ];
}

class ProductAttributeModel extends Equatable {
  final int attributeId;
  final String name;
  final String nameAr;
  final String value;

  const ProductAttributeModel({
    this.attributeId = 0,
    required this.name,
    this.nameAr = '',
    required this.value,
  });

  factory ProductAttributeModel.fromJson(Map<String, dynamic> json) {
    final name = _readString(json, ['attributeName', 'name']);
    return ProductAttributeModel(
      attributeId: _readInt(json, ['productAttributeId', 'attribute_Id']),
      name: _readString(json, [
        'name_En',
        'attribute_Name_En',
        'attributeName',
        'name',
      ], fallback: name),
      nameAr: _readString(json, [
        'name_Ar',
        'attribute_Name_Ar',
      ], fallback: name),
      value: _readString(json, ['value']),
    );
  }

  String localizedName(String languageCode) {
    return languageCode == 'ar' && nameAr.trim().isNotEmpty ? nameAr : name;
  }

  @override
  List<Object?> get props => [attributeId, name, nameAr, value];
}

class ProductBranchStockModel extends Equatable {
  final String branchName;
  final int availableQuantity;

  const ProductBranchStockModel({
    required this.branchName,
    required this.availableQuantity,
  });

  factory ProductBranchStockModel.fromJson(Map<String, dynamic> json) {
    return ProductBranchStockModel(
      branchName: _readString(json, ['branchName'], fallback: 'Branch'),
      availableQuantity: _readInt(json, ['availableQuantity', 'quantity']),
    );
  }

  @override
  List<Object?> get props => [branchName, availableQuantity];
}

class ProductDiscountModel extends Equatable {
  final String id;
  final double discountPercentage;
  final DateTime? startDate;
  final DateTime? endDate;

  const ProductDiscountModel({
    required this.id,
    required this.discountPercentage,
    this.startDate,
    this.endDate,
  });

  factory ProductDiscountModel.fromJson(Map<String, dynamic> json) {
    return ProductDiscountModel(
      id: _readString(json, ['id']),
      discountPercentage: _readDouble(json, ['discountPercentage']),
      startDate: DateTime.tryParse(_readString(json, ['startDate'])),
      endDate: DateTime.tryParse(_readString(json, ['endDate'])),
    );
  }

  @override
  List<Object?> get props => [id, discountPercentage, startDate, endDate];
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value != null && value is! Map && value is! List) {
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
  }
  return fallback;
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

class ProductPaginationModel extends Equatable {
  final List<ProductModel> items;
  final int pageNumber;
  final int totalPages;
  final int totalCount;
  final bool hasNextPage;

  const ProductPaginationModel({
    required this.items,
    required this.pageNumber,
    required this.totalPages,
    required this.totalCount,
    required this.hasNextPage,
  });

  factory ProductPaginationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final source = data is Map ? Map<String, dynamic>.from(data) : json;
    final items = source['items'];
    return ProductPaginationModel(
      items:
          items is List
              ? items
                  .whereType<Map>()
                  .map(
                    (item) =>
                        ProductModel.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList()
              : [],
      pageNumber: _readInt(source, ['pageNumber']),
      totalPages: _readInt(source, ['totalPages']),
      totalCount: _readInt(source, ['totalCount']),
      hasNextPage:
          source.containsKey('hasNextPage')
              ? _readBool(source, ['hasNextPage'])
              : _readInt(source, ['pageNumber']) <
                  _readInt(source, ['totalPages']),
    );
  }

  @override
  List<Object?> get props => [
    items,
    pageNumber,
    totalPages,
    totalCount,
    hasNextPage,
  ];
}
