import 'dart:ui' as ui;

import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/controller/favorites_cubit.dart';
import 'package:tulip/controller/favorites_state.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/glass_container.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/core/widgets/press_scale.dart';
import 'package:tulip/screen/widget/category_icon.dart';
import 'package:tulip/utils/global_function/number_format.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Height of a default [ItemProduct] card. Grids and rails hosting these
/// cards size themselves off this constant (spacing comes from the parent).
const double kProductGridCellHeight = 300;

/// Width used when the card sits in a horizontal rail (unbounded width).
const double kProductRailCardWidth = 172;

const double _productImageHeight = 168;

class ItemProduct extends StatelessWidget {
  final ProductModel product;
  final bool discount;
  final bool expandedShowCart;
  final bool compactHome;

  /// Disable when the same product can appear twice on one screen (Hero
  /// tags must be unique per route).
  final bool hero;
  const ItemProduct({
    super.key,
    required this.product,
    required this.discount,
    this.expandedShowCart = false,
    this.compactHome = false,
    this.hero = true,
  });

  void _open() => ToWithFade(AppRoutes.productDetails, arguments: product);

  @override
  Widget build(BuildContext context) {
    final showDiscount = discount && product.hasDiscount;

    if (compactHome) {
      return _HomeProductCard(product: product, showDiscount: showDiscount);
    }

    if (expandedShowCart) {
      return PressScale(
        onTap: _open,
        child: GlassContainer(
          height: 136,
          margin: const EdgeInsets.only(bottom: AppDesign.space12),
          padding: const EdgeInsets.all(AppDesign.space8),
          child: Row(
            children: [
              _ProductImagePane(product: product, showDiscount: showDiscount),
              const SizedBox(width: AppDesign.space12),
              Expanded(child: _ExpandedProductInfo(product: product)),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.hasBoundedWidth
                ? constraints.maxWidth
                : kProductRailCardWidth;

        return Semantics(
          button: true,
          label: product.localizedName(context.locale.languageCode),
          child: PressScale(
            onTap: _open,
            scaleTo: .95,
            child: GlassContainer(
              width: width,
              height: kProductGridCellHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: SizedBox(
                      height: _productImageHeight,
                      child: Stack(
                        clipBehavior: Clip.none,
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppDesign.radiusMd,
                            ),
                            child: ColoredBox(
                              color: AppDesign.surfaceMuted(context),
                              child: HeroMode(
                                enabled: hero,
                                child: Hero(
                                  tag: 'product-${product.id}',
                                  child: ProductImage(
                                    product: product,
                                    height: _productImageHeight,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (showDiscount)
                            PositionedDirectional(
                              top: AppDesign.space8,
                              start: AppDesign.space8,
                              child: SaleTag(percent: product.discountPercent),
                            ),
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: _FavoriteAction(product: product),
                          ),
                          PositionedDirectional(
                            bottom: 0,
                            end: 0,
                            child: QuickAddButton(product: product),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CategoryLabel(product: product),
                          const SizedBox(height: 4),
                          Text(
                            product.localizedName(context.locale.languageCode),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppDesign.strongText(context),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(child: _PriceLine(product: product)),
                              if (product.rating > 0)
                                _RatingPill(rating: product.rating),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  final ProductModel product;

  const _CategoryLabel({required this.product});

  @override
  Widget build(BuildContext context) {
    if (product.stock <= 0) {
      return Text(
        context.tr('out_of_stock'),
        maxLines: 1,
        style: TextStyle(
          color:
              AppDesign.isDark(context)
                  ? const Color(0xffF97066)
                  : ColorManager.errorColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    final label =
        product.brandName.trim().isNotEmpty
            ? product.brandName
            : product.categoryLabel.trim().isNotEmpty
            ? product.categoryLabel
            : context.tr(_categoryKey(product.categoryId));

    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: AppDesign.mutedText(context),
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  final double rating;

  const _RatingPill({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          AppIconName.starFilled,
          size: 13,
          color: ColorManager.ratingStarColor,
        ),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppDesign.strongText(context),
          ),
        ),
      ],
    );
  }
}

class _HomeProductCard extends StatelessWidget {
  final ProductModel product;
  final bool showDiscount;

  const _HomeProductCard({required this.product, required this.showDiscount});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () => ToWithFade(AppRoutes.productDetails, arguments: product),
      child: GlassContainer(
        width: 150,
        height: 210,
        margin: const EdgeInsetsDirectional.only(end: AppDesign.space12),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 124,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDesign.radiusMd),
                    child: ColoredBox(
                      color: AppDesign.softSurface(context),
                      child: Icon(
                        categoryIconData(product.categoryId),
                        color: AppDesign.accentText(context),
                        size: 40,
                      ),
                    ),
                  ),
                  if (showDiscount)
                    PositionedDirectional(
                      top: AppDesign.space8,
                      start: AppDesign.space8,
                      child: SaleTag(percent: product.discountPercent),
                    ),
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: _FavoriteAction(product: product),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                product.localizedName(context.locale.languageCode),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppDesign.strongText(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: _PriceText(
                price: product.price,
                fontSize: 15,
                color: AppDesign.accentText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImagePane extends StatelessWidget {
  final ProductModel product;
  final bool showDiscount;

  const _ProductImagePane({required this.product, required this.showDiscount});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDesign.radiusMd),
      child: SizedBox(
        width: 116,
        height: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: AppDesign.surfaceMuted(context),
              child: ProductImage(product: product, fit: BoxFit.cover),
            ),
            if (showDiscount)
              PositionedDirectional(
                top: 6,
                start: 6,
                child: SaleTag(percent: product.discountPercent),
              ),
            PositionedDirectional(
              top: -2,
              end: -2,
              child: _FavoriteAction(product: product),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteAction extends StatelessWidget {
  final ProductModel product;

  const _FavoriteAction({required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        final isFavorite = state.isFavoriteProduct(product);
        return FavoriteBubble(
          isFavorite: isFavorite,
          onTap: () async {
            if (!await requireAuth(
              context,
              messageKey: 'auth_required_favorite_message',
            )) {
              return;
            }
            if (context.mounted) {
              context.read<FavoritesCubit>().toggleFavorite(product);
            }
          },
        );
      },
    );
  }
}

/// Round heart button that bursts when the product becomes a favorite.
/// Visual 36px, hit area 44px.
class FavoriteBubble extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;
  final double size;

  const FavoriteBubble({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    final heart = ColorManager.errorColor;
    return Semantics(
      button: true,
      toggled: isFavorite,
      label: context.tr('wishlist'),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: BurstOnActivate(
          active: isFavorite,
          color: heart,
          size: AppDesign.minTouchTarget,
          child: AnimatedContainer(
            duration: AppDesign.motion(context, AppDesign.normal),
            height: size,
            width: size,
            decoration: BoxDecoration(
              color:
                  isFavorite
                      ? heart
                      : AppDesign.surface(context).withValues(alpha: .94),
              shape: BoxShape.circle,
              boxShadow: AppDesign.softShadow(context, alpha: .12),
            ),
            alignment: Alignment.center,
            child: AppIcon(
              isFavorite ? AppIconName.heartFilled : AppIconName.heartOutline,
              size: size * .44,
              color: isFavorite ? Colors.white : AppDesign.strongText(context),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gradient "+" on product cards: adds straight to the cart and morphs into
/// a check. Products with variants open the details screen instead so the
/// shopper can pick one.
class QuickAddButton extends StatefulWidget {
  final ProductModel product;

  const QuickAddButton({super.key, required this.product});

  @override
  State<QuickAddButton> createState() => _QuickAddButtonState();
}

class _QuickAddButtonState extends State<QuickAddButton> {
  bool _busy = false;

  Future<void> _add() async {
    final product = widget.product;
    if (product.variants.isNotEmpty || product.stock <= 0) {
      ToWithFade(AppRoutes.productDetails, arguments: product);
      return;
    }
    if (!await requireAuth(context, messageKey: 'auth_required_cart_message')) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    await context.read<CartCubit>().addProduct(product);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (p, c) => p.items != c.items,
      builder: (context, state) {
        final inCart = state.containsProduct(widget.product);
        final duration = AppDesign.motion(context, AppDesign.slow);

        return Semantics(
          button: true,
          label: context.tr(inCart ? 'added_to_cart' : 'add_to_cart'),
          excludeSemantics: true,
          child: PressScale(
            onTap: inCart || _busy ? null : _add,
            scaleTo: .88,
            child: SizedBox(
              width: AppDesign.minTouchTarget,
              height: AppDesign.minTouchTarget,
              child: Center(
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppDesign.spring,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient:
                        inCart
                            ? LinearGradient(
                              colors: [
                                ColorManager.successColor,
                                ColorManager.successColor,
                              ],
                            )
                            : AppDesign.brandGradient(),
                    border: Border.all(
                      color: AppDesign.surface(context),
                      width: 3,
                    ),
                    boxShadow: AppDesign.brandShadow(alpha: inCart ? .0 : .35),
                  ),
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: AppDesign.spring,
                    transitionBuilder:
                        (child, animation) => RotationTransition(
                          turns: Tween<double>(
                            begin: -.25,
                            end: 0,
                          ).animate(animation),
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        ),
                    child:
                        _busy
                            ? const SizedBox(
                              key: ValueKey('busy'),
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : Icon(
                              inCart ? Icons.check_rounded : Icons.add_rounded,
                              key: ValueKey(inCart),
                              size: 22,
                              color: Colors.white,
                            ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class ProductImage extends StatelessWidget {
  final ProductModel product;
  final double height;
  final double? width;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.product,
    this.height = 92,
    this.width,
    this.fit = BoxFit.contain,
  });

  Widget _fallback(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: AppDesign.surfaceMuted(context),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: Opacity(
        opacity: .5,
        child: Image.asset(
          'assets/images/app_logo.png',
          height: height * .4,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (product.hasNetworkImage) {
      return Image.network(
        product.imageAsset,
        height: height,
        width: width,
        fit: fit,
        semanticLabel: product.localizedName(context.locale.languageCode),
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: AppDesign.motion(context, AppDesign.slow),
            curve: AppDesign.curve,
            child: child,
          );
        },
        errorBuilder: (context, _, __) => _fallback(context),
      );
    }

    return Image.asset(
      product.imageAsset,
      height: height,
      width: width,
      fit: fit,
      semanticLabel: product.localizedName(context.locale.languageCode),
      errorBuilder: (context, _, __) => _fallback(context),
    );
  }
}

class _ExpandedProductInfo extends StatelessWidget {
  final ProductModel product;

  const _ExpandedProductInfo({required this.product});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.localizedName(context.locale.languageCode),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppDesign.strongText(context),
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            product.localizedDescription(context.locale.languageCode),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppDesign.mutedText(context),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const Spacer(),
          _PriceLine(product: product),
        ],
      ),
    );
  }
}

/// Gradient "-20%" tag for discounted products.
class SaleTag extends StatelessWidget {
  final int percent;

  const SaleTag({super.key, required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffF04438), Color(0xffC01048)],
        ),
        borderRadius: BorderRadius.circular(AppDesign.radiusPill),
        boxShadow: [
          BoxShadow(
            color: const Color(0xffC01048).withValues(alpha: .35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        '-$percent%',
        textDirection: ui.TextDirection.ltr,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          height: 1.2,
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final ProductModel product;

  const _PriceLine({required this.product});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 6,
      children: [
        _PriceText(
          price: product.price,
          fontSize: 16.5,
          color:
              product.hasDiscount
                  ? (AppDesign.isDark(context)
                      ? const Color(0xffF97066)
                      : ColorManager.errorColor)
                  : AppDesign.strongText(context),
        ),
        if (product.hasDiscount)
          Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: Text(
              formatPrice(product.oldPrice!),
              maxLines: 1,
              style: TextStyle(
                color: AppDesign.mutedText(context),
                fontSize: 12,
                decoration: TextDecoration.lineThrough,
                decorationColor: AppDesign.mutedText(context),
              ),
            ),
          ),
      ],
    );
  }
}

class _PriceText extends StatelessWidget {
  final double price;
  final double fontSize;
  final Color color;

  const _PriceText({
    required this.price,
    required this.fontSize,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: formatPrice(price),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          TextSpan(
            text: ' ${AppStorage.currency}',
            style: TextStyle(
              fontSize: fontSize * .7,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: color, height: 1.2),
    );
  }
}

String _categoryKey(String id) {
  switch (id) {
    case 'beauty':
      return 'category_beauty';
    case 'home_garden':
      return 'category_home_garden';
    case 'clothing':
      return 'category_clothing';
    case 'electronic':
      return 'category_electronics';
    case 'footwear':
      return 'category_footwear';
    case 'photography':
      return 'category_photography';
    default:
      return 'category';
  }
}
