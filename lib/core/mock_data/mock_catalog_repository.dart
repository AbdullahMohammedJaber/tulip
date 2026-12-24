import 'dart:async';

import 'package:tulip/core/models/ad_banner_model.dart';
import 'package:tulip/core/models/banner_model.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/models/category_model.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/models/user_model.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';

class HomeMockData {
  final List<BannerModel> banners;
  final List<AdBannerModel> ads;
  final List<CategoryModel> categories;
  final List<ProductModel> discountedProducts;
  final List<ProductModel> popularProducts;
  final List<ProductModel> bestSellers;

  const HomeMockData({
    required this.banners,
    required this.ads,
    required this.categories,
    required this.discountedProducts,
    required this.popularProducts,
    required this.bestSellers,
  });
}

class MockCatalogRepository {
  final HttpClient _httpClient;

  MockCatalogRepository({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient();

  Future<HomeMockData> getHomeData() async {
    if (testMode) {
      await _fakeDelay();
      return HomeMockData(
        banners: banners,
        ads: const [],
        categories: categories,
        discountedProducts:
            products.where((product) => product.hasDiscount).take(3).toList(),
        popularProducts:
            products.where((product) => product.isPopular).take(3).toList(),
        bestSellers:
            products.where((product) => product.isBestSeller).take(3).toList(),
      );
    }

    await _fakeDelay();
    final homeCategories = await getCategories(pageNumber: 1);
    final homeProducts = await getProducts(pageNumber: 1);
    final homeAds = await getAds();
    return HomeMockData(
      banners: banners,
      ads: homeAds,
      categories: homeCategories.items,
      discountedProducts:
          homeProducts.items.where((product) => product.hasDiscount).toList(),
      popularProducts: homeProducts.items,
      bestSellers:
          homeProducts.items.where((product) => product.isBestSeller).toList(),
    );
  }

  Future<List<AdBannerModel>> getAds() async {
    final result = await _httpClient.request<List<AdBannerModel>>(
      path: ApiService.cms,
      method: RequestMethode.GET.name,
      withAuth: false,
      converter:
          (json) =>
              json is Map
                  ? AdBannerModel.listFromCms(Map<String, dynamic>.from(json))
                  : const <AdBannerModel>[],
    );

    if (result.isSuccess && result.data != null) return result.data!;
    return const [];
  }

  Future<ProductPaginationModel> getProducts({
    int pageNumber = 1,
    String query = '',
    String? categoryId,
    String? branchId,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    String? lang,
  }) async {
    final params = <String, dynamic>{
      'PageNumber': pageNumber,
      'IsActive': true,
      'lang': lang ?? AppStorage.lang,
    };
    if (query.trim().isNotEmpty) {
      params['Search'] = query.trim();
    }
    if (categoryId?.trim().isNotEmpty ?? false) {
      params['CategoryId'] = categoryId!.trim();
    }
    if (branchId?.trim().isNotEmpty ?? false) {
      params['branchId'] = branchId!.trim();
    }
    if (minPrice != null) {
      params['MinPrice'] = minPrice;
    }
    if (maxPrice != null) {
      params['MaxPrice'] = maxPrice;
    }
    if (minRating != null) {
      params['MinRating'] = minRating;
    }

    final result = await _httpClient.request<ProductPaginationModel>(
      path: ApiService.products,
      method: RequestMethode.GET.name,
      queryParameters: params,
      converter:
          (json) =>
              json is Map
                  ? ProductPaginationModel.fromJson(Map.from(json))
                  : const ProductPaginationModel(
                    items: [],
                    pageNumber: 1,
                    totalPages: 1,
                    totalCount: 0,
                    hasNextPage: false,
                  ),
    );

    if (result.isSuccess && result.data != null) {
      return result.data!;
    }

    if (!result.isNoInternet) {
      throw Exception(result.message?.toString() ?? 'Unable to load products');
    }

    final normalizedQuery = query.trim().toLowerCase();

    final filtered =
        products.where((product) {
          final matchesQuery =
              normalizedQuery.isEmpty ||
              product.name.toLowerCase().contains(normalizedQuery) ||
              product.nameAr.toLowerCase().contains(normalizedQuery) ||
              product.description.toLowerCase().contains(normalizedQuery) ||
              product.descriptionAr.toLowerCase().contains(normalizedQuery);
          final matchesCategory =
              categoryId == null || product.categoryId == categoryId;
          final matchesMin = minPrice == null || product.price >= minPrice;
          final matchesMax = maxPrice == null || product.price <= maxPrice;
          final matchesRating =
              minRating == null || product.rating >= minRating;
          return matchesQuery &&
              matchesCategory &&
              matchesMin &&
              matchesMax &&
              matchesRating;
        }).toList();

    return ProductPaginationModel(
      items: filtered,
      pageNumber: pageNumber,
      totalPages: 1,
      totalCount: filtered.length,
      hasNextPage: false,
    );
  }

  Future<CategoryPaginationModel> getCategories({int pageNumber = 1}) async {
    final result = await _httpClient.request<CategoryPaginationModel>(
      path: ApiService.categories,
      method: RequestMethode.GET.name,
      queryParameters: {'PageNumber': pageNumber, 'IsActive': true},
      converter:
          (json) =>
              json is Map
                  ? CategoryPaginationModel.fromJson(Map.from(json))
                  : CategoryPaginationModel.empty(),
    );

    if (result.isSuccess && result.data != null) {
      return result.data!;
    }

    if (result.isNoInternet) {
      await _fakeDelay();
      return CategoryPaginationModel(
        items: categories,
        pageNumber: pageNumber,
        pageSize: categories.length,
        totalPages: 1,
        totalCount: categories.length,
        hasPreviousPage: false,
        hasNextPage: false,
      );
    }

    throw Exception(result.message?.toString() ?? 'Unable to load categories');
  }

  Future<ProductModel?> getProductById(String id) async {
    final result = await _httpClient.request<ProductModel>(
      path: ApiService.productDetails,
      method: RequestMethode.GET.name,
      queryParameters: {'id': id, 'lang': AppStorage.lang},
      converter:
          (json) =>
              json is Map
                  ? ProductModel.fromJson(Map.from(json))
                  : throw Exception('Invalid product response'),
    );

    if (result.isSuccess && result.data != null) return result.data;
    if (!result.isNoInternet) {
      throw Exception(result.message?.toString() ?? 'Unable to load product');
    }

    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Future<UserModel> getProfile() async {
    await _fakeDelay();
    return const UserModel(
      name: 'Ahmad Samer Ali',
      email: 'user@gmail.com',
      phone: '+963 4563 2548 52',
      avatarAsset: 'assets/test/user.png',
    );
  }

  Future<void> logout() async {
    final result = await _httpClient.request<Object?>(
      path: ApiService.logout,
      method: RequestMethode.POST.name,
      converter: (_) => null,
    );

    if (result.isSuccess) return;

    throw Exception(result.message?.toString() ?? 'Unable to logout');
  }

  Future<void> deleteAccount() async {
    final result = await _httpClient.request<Object?>(
      path: ApiService.profileMe,
      method: RequestMethode.DELETE.name,
      converter: (_) => null,
    );

    if (result.isSuccess) return;

    throw Exception(result.message?.toString() ?? 'Unable to delete account');
  }

  Future<void> _fakeDelay() =>
      Future<void>.delayed(const Duration(milliseconds: 250));

  static const List<BannerModel> banners = [
    BannerModel(id: 'banner-1', imageAsset: 'assets/test/ban1.png'),
    BannerModel(id: 'banner-2', imageAsset: 'assets/test/ban2.png'),
    BannerModel(id: 'banner-3', imageAsset: 'assets/test/ban3.png'),
    BannerModel(id: 'banner-4', imageAsset: 'assets/test/ban4.png'),
  ];

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'beauty',
      name: 'Beauty',
      nameAr: 'الجمال',
      iconAsset: '',
    ),
    CategoryModel(
      id: 'home_garden',
      name: 'Home & Garden',
      nameAr: 'المنزل والحديقة',
      iconAsset: '',
    ),
    CategoryModel(
      id: 'clothing',
      name: 'Clothing',
      nameAr: 'الملابس',
      iconAsset: '',
    ),
    CategoryModel(
      id: 'electronic',
      name: 'Electronic',
      nameAr: 'الإلكترونيات',
      iconAsset: '',
    ),
    CategoryModel(
      id: 'footwear',
      name: 'Footwear',
      nameAr: 'الأحذية',
      iconAsset: '',
    ),
    CategoryModel(
      id: 'photography',
      name: 'Photography',
      nameAr: 'التصوير',
      iconAsset: '',
    ),
  ];

  static const List<ProductModel> products = [
    ProductModel(
      id: 'p1',
      name: 'Smart Casual Shirt',
      nameAr: 'قميص كاجوال ذكي',
      description: 'Soft everyday shirt with a clean casual fit.',
      descriptionAr: 'قميص يومي ناعم بتصميم كاجوال أنيق ومريح.',
      price: 29.99,
      imageAsset:
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=800&q=80&auto=format&fit=crop',
      categoryId: 'clothing',
      rating: 4.8,
      stock: 8,
      isPopular: true,
    ),
    ProductModel(
      id: 'p2',
      name: 'Wireless Headphones',
      nameAr: 'سماعات لاسلكية',
      description: 'Compact wireless audio for everyday listening.',
      descriptionAr: 'سماعات لاسلكية مدمجة للاستماع اليومي بجودة واضحة.',
      price: 49.99,
      imageAsset:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80&auto=format&fit=crop',
      categoryId: 'electronic',
      rating: 4.7,
      stock: 15,
      isPopular: true,
    ),
    ProductModel(
      id: 'p3',
      name: 'Nike Air Force 1 07',
      nameAr: 'نايكي إير فورس 1 07',
      description: 'Classic low-top sneakers with fresh color details.',
      descriptionAr: 'حذاء رياضي كلاسيكي منخفض بتفاصيل ألوان عصرية.',
      price: 115.00,
      imageAsset:
          'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=800&q=80&auto=format&fit=crop',
      categoryId: 'footwear',
      rating: 4.5,
      stock: 25,
      isBestSeller: true,
    ),
    ProductModel(
      id: 'p4',
      name: 'Apple AirPods Pro (2nd Generation)',
      nameAr: 'آبل إيربودز برو الجيل الثاني',
      description: 'Noise-cancelling earbuds with wireless charging case.',
      descriptionAr: 'سماعات أذن بعزل ضوضاء مع علبة شحن لاسلكية.',
      price: 249.00,
      oldPrice: 299.00,
      imageAsset:
          'https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?w=800&q=80&auto=format&fit=crop',
      categoryId: 'electronic',
      rating: 4.4,
      stock: 6,
      isPopular: true,
      isBestSeller: true,
    ),
    ProductModel(
      id: 'p5',
      name: 'Premium Leather Smart Watch Band',
      nameAr: 'سوار ساعة ذكية من الجلد الفاخر',
      description: 'Leather strap with a smooth buckle and daily comfort.',
      descriptionAr: 'سوار جلدي بمشبك مريح مناسب للاستخدام اليومي.',
      price: 45.00,
      oldPrice: 60.00,
      imageAsset:
          'https://images.unsplash.com/photo-1524805444758-089113d48a6d?w=800&q=80&auto=format&fit=crop',
      categoryId: 'home_garden',
      rating: 4.2,
      stock: 30,
      isBestSeller: true,
    ),
    ProductModel(
      id: 'p6',
      name: 'Sony Alpha a7 III Mirrorless Digital Camera',
      nameAr: 'كاميرا سوني ألفا a7 III بدون مرآة',
      description: 'Full-frame mirrorless camera for photography lovers.',
      descriptionAr: 'كاميرا فل فريم بدون مرآة لعشاق التصوير الاحترافي.',
      price: 1998.00,
      imageAsset:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=800&q=80&auto=format&fit=crop',
      categoryId: 'photography',
      rating: 4.1,
      stock: 0,
      isPopular: true,
    ),
    ProductModel(
      id: 'p7',
      name: 'Modern Storage Box',
      nameAr: 'صندوق تخزين عصري',
      description: 'Minimal storage organizer for home and office shelves.',
      descriptionAr: 'منظم تخزين بسيط لرفوف المنزل والمكتب.',
      price: 19.99,
      imageAsset:
          'https://images.unsplash.com/photo-1607166452427-7e4477079cb9?w=800&q=80&auto=format&fit=crop',
      categoryId: 'home_garden',
      rating: 4.3,
      stock: 20,
      isBestSeller: true,
    ),
    ProductModel(
      id: 'p8',
      name: 'Beauty Care Essentials Kit',
      nameAr: 'مجموعة أساسيات العناية بالجمال',
      description: 'Daily personal care kit with travel-friendly packaging.',
      descriptionAr: 'مجموعة عناية شخصية يومية بعبوة مناسبة للسفر.',
      price: 24.99,
      imageAsset:
          'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=800&q=80&auto=format&fit=crop',
      categoryId: 'beauty',
      rating: 4,
      stock: 40,
      isPopular: true,
    ),
  ];
}
