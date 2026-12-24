import 'dart:async';

import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/controller/favorites_cubit.dart';
import 'package:tulip/controller/favorites_state.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/directional_arrow_icon.dart';
import 'package:tulip/core/widgets/glass_container.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/screen/tools/product_tools_bar.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/screen/widget/item_product.dart' as product_card;
import 'package:tulip/utils/global_function/number_format.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

enum _LoadStatus { loading, success, error }

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  _LoadStatus _status = _LoadStatus.loading;
  ProductModel? _product;
  ProductVariantModel? _selectedVariant;
  int _quantity = 1;
  bool _showAddedToCart = false;
  ProductModel? _addedProduct;
  Timer? _addedToCartTimer;
  final GlobalKey _bottomBarKey = GlobalKey();
  double _bottomBarHeight = 110;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  @override
  void dispose() {
    _addedToCartTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    setState(() => _status = _LoadStatus.loading);
    try {
      final product =
          await MockCatalogRepository().getProductById(widget.product.id) ??
          widget.product;
      if (!mounted) return;
      setState(() {
        _product = product;
        _status = _LoadStatus.success;
      });
      context.read<ShoppingToolsCubit>().recordView(product);
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = _LoadStatus.error);
    }
  }

  void _scheduleBottomBarMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final renderBox =
          _bottomBarKey.currentContext?.findRenderObject() as RenderBox?;
      final height = renderBox?.size.height;
      if (height != null &&
          height > 0 &&
          (height - _bottomBarHeight).abs() > 0.5) {
        setState(() => _bottomBarHeight = height);
      }
    });
  }

  void _onAddedToCart(ProductModel product) {
    _addedToCartTimer?.cancel();
    setState(() {
      _addedProduct = product;
      _showAddedToCart = true;
    });
    _addedToCartTimer = Timer(const Duration(milliseconds: 1900), () {
      if (mounted) setState(() => _showAddedToCart = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = _product ?? widget.product;
    final isLoading = _status == _LoadStatus.loading;
    final isError = _status == _LoadStatus.error;

    if (!isError) _scheduleBottomBarMeasure();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Stack(
        children: [
          Scaffold(
            extendBody: true,
            bottomNavigationBar:
                isError || isLoading
                    ? null
                    : _BottomActions(
                      key: _bottomBarKey,
                      product: product,
                      selectedVariant: _selectedVariant,
                      quantity: _quantity,
                      onAdded: _onAddedToCart,
                    ),
            body:
                isLoading
                    ? const _ProductDetailsLoading()
                    : isError
                    ? _ErrorState(onRetry: _loadProduct)
                    : CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        _ProductMediaAppBar(product: product),
                        SliverToBoxAdapter(
                          child: Transform.translate(
                            offset: const Offset(0, -28),
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(AppDesign.radiusXl + 4),
                                ),
                              ),
                              padding: EdgeInsets.fromLTRB(
                                AppDesign.gutter,
                                AppDesign.space12,
                                AppDesign.gutter,
                                AppDesign.space16 + _bottomBarHeight,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Center(
                                    child: Container(
                                      width: 40,
                                      height: 4,
                                      margin: const EdgeInsets.only(bottom: 16),
                                      decoration: BoxDecoration(
                                        color: AppDesign.borderColor(context),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                  Reveal(
                                    child: _ProductInfo(
                                      product: product,
                                      selectedVariant: _selectedVariant,
                                    ),
                                  ),
                                  Reveal(
                                    index: 1,
                                    child: ProductToolsBar(product: product),
                                  ),
                                  if (product.variants.isNotEmpty)
                                    Reveal(
                                      index: 1,
                                      child: _VariantSelector(
                                        variants: product.variants,
                                        selectedVariant: _selectedVariant,
                                        onChanged:
                                            (variant) => setState(
                                              () => _selectedVariant = variant,
                                            ),
                                      ),
                                    ),
                                  Reveal(
                                    index: 2,
                                    child: _QuantitySelector(
                                      quantity: _quantity,
                                      maxQuantity:
                                          _selectedVariant?.stock ??
                                          product.stock,
                                      onChanged:
                                          (quantity) => setState(
                                            () => _quantity = quantity,
                                          ),
                                    ),
                                  ),
                                  Reveal(
                                    index: 3,
                                    child: _DescriptionCard(product: product),
                                  ),
                                  Reveal(index: 4, child: const _NotesCard()),
                                  if ((_selectedVariant?.attributes ?? const [])
                                      .isNotEmpty)
                                    _AttributesCard(
                                      attributes: _selectedVariant!.attributes,
                                    ),
                                  if (product.branchStock.isNotEmpty)
                                    _BranchStockCard(
                                      branchStock: product.branchStock,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
          _AddedToCartOverlay(
            visible: _showAddedToCart,
            product: _addedProduct ?? product,
          ),
        ],
      ),
    );
  }
}

class _ProductDetailsLoading extends StatelessWidget {
  const _ProductDetailsLoading();

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDesign.radiusSm);
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(
            width: double.infinity,
            height: 420,
            borderRadius: BorderRadius.zero,
          ),
          Padding(
            padding: const EdgeInsets.all(AppDesign.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 120, height: 14, borderRadius: radius),
                const SizedBox(height: 12),
                ShimmerBox(
                  width: double.infinity,
                  height: 26,
                  borderRadius: radius,
                ),
                const SizedBox(height: 8),
                ShimmerBox(width: 200, height: 26, borderRadius: radius),
                const SizedBox(height: 20),
                ShimmerBox(width: 150, height: 34, borderRadius: radius),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stretching, zooming image header with floating frosted actions.
class _ProductMediaAppBar extends StatefulWidget {
  final ProductModel product;

  const _ProductMediaAppBar({required this.product});

  @override
  State<_ProductMediaAppBar> createState() => _ProductMediaAppBarState();
}

class _ProductMediaAppBarState extends State<_ProductMediaAppBar> {
  late final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images =
        product.imageUrls.isEmpty ? [product.imageAsset] : product.imageUrls;
    final height = (MediaQuery.of(context).size.height * .52).clamp(
      360.0,
      480.0,
    );
    // Inset the image inside the header so it sits clear of the floating
    // actions and is shown whole (contain) instead of being cropped.
    final imagePadding = EdgeInsets.fromLTRB(
      AppDesign.space8,
      MediaQuery.of(context).padding.top + 52,
      AppDesign.space8,
      AppDesign.space8,
    );

    return SliverAppBar(
      expandedHeight: height,
      stretch: true,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      backgroundColor: ColorManager.primaryStrong,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      toolbarHeight: 64,
      titleSpacing: 12,
      title: Row(
        children: [
          _RoundSvgAction(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onTap: () => Navigator.maybePop(context),
            child: DirectionalBackIcon(
              color: AppDesign.strongText(context),
              size: 16,
            ),
          ),
          const Spacer(),
          BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, state) {
              final isFavorite = state.isFavoriteProduct(product);
              return product_card.FavoriteBubble(
                size: 44,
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
          ),
        ],
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: AppDesign.surfaceMuted(context),
              child: PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) {
                  final image = Padding(
                    padding: imagePadding,
                    child: product_card.ProductImage(
                      product: product.copyForImage(images[index]),
                      height: height - imagePadding.vertical,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  );
                  if (index != 0) return image;
                  return Hero(tag: 'product-${product.id}', child: image);
                },
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 140,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: .35),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (images.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 44,
                child: _MediaDots(count: images.length, index: _index),
              ),
          ],
        ),
      ),
    );
  }
}

class _MediaDots extends StatelessWidget {
  final int count;
  final int index;

  const _MediaDots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassContainer(
        frosted: true,
        borderRadius: AppDesign.radiusPill,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        fillAlpha: .55,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: AppDesign.motion(context, AppDesign.slow),
                curve: AppDesign.spring,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == index ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  gradient: i == index ? AppDesign.brandGradient() : null,
                  color:
                      i == index
                          ? null
                          : AppDesign.strongText(
                            context,
                          ).withValues(alpha: .25),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 44px frosted circle floating over the product photo.
class _RoundSvgAction extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String? tooltip;

  const _RoundSvgAction({
    required this.child,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: GlassContainer(
          frosted: true,
          width: AppDesign.minTouchTarget,
          height: AppDesign.minTouchTarget,
          borderRadius: AppDesign.minTouchTarget / 2,
          blurSigma: AppDesign.blurSm,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _ProductInfo extends StatelessWidget {
  final ProductModel product;
  final ProductVariantModel? selectedVariant;

  const _ProductInfo({required this.product, this.selectedVariant});

  @override
  Widget build(BuildContext context) {
    final price = selectedVariant?.price ?? product.price;
    final oldPrice =
        selectedVariant != null
            ? (selectedVariant!.hasDiscount
                ? selectedVariant!.originalPrice
                : null)
            : product.oldPrice;
    final showOldPrice = oldPrice != null && oldPrice > price;
    final muted = AppDesign.mutedText(context);
    final strong = AppDesign.strongText(context);
    final isDark = AppDesign.isDark(context);
    final saleColor =
        isDark ? const Color(0xffF97066) : ColorManager.errorColor;
    final successColor =
        isDark ? const Color(0xff47CD89) : ColorManager.successColor;
    final inStock = product.stock > 0;

    final meta = [
      if (product.brandName.trim().isNotEmpty) product.brandName.trim(),
      if (product.categoryLabel.trim().isNotEmpty) product.categoryLabel.trim(),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (meta.isNotEmpty)
              Expanded(
                child: Text(
                  meta.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppDesign.accentText(context),
                  ),
                ),
              )
            else
              const Spacer(),
            _StatusChip(
              label:
                  inStock ? context.tr('in_stock') : context.tr('out_of_stock'),
              color: inStock ? successColor : saleColor,
              icon: inStock ? Icons.check_circle_rounded : Icons.cancel_rounded,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          product.localizedName(context.locale.languageCode),
          style: TextStyle(
            fontSize: 24,
            height: 1.3,
            fontWeight: FontWeight.w900,
            color: strong,
          ),
        ),
        if (product.rating > 0) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 2),
                  child: AppIcon(
                    i <= product.rating.round()
                        ? AppIconName.starFilled
                        : AppIconName.star,
                    size: 16,
                    color:
                        i <= product.rating.round()
                            ? ColorManager.ratingStarColor
                            : AppDesign.borderColor(context),
                  ),
                ),
              const SizedBox(width: 6),
              Text(
                product.rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: strong,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppDesign.softSurface(context),
            borderRadius: BorderRadius.circular(AppDesign.radiusLg),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedNumber(
                      value: price,
                      format:
                          (value) =>
                              '${formatPrice(value)} ${AppStorage.currency}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: showOldPrice ? saleColor : strong,
                      ),
                    ),
                    if (showOldPrice)
                      Text(
                        '${formatPrice(oldPrice)} ${AppStorage.currency}',
                        style: TextStyle(
                          color: muted,
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (showOldPrice)
                product_card.SaleTag(
                  percent: ((1 - price / oldPrice) * 100).round(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _StatusChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(AppDesign.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _VariantSelector extends StatelessWidget {
  final List<ProductVariantModel> variants;
  final ProductVariantModel? selectedVariant;
  final ValueChanged<ProductVariantModel?> onChanged;

  const _VariantSelector({
    required this.variants,
    required this.selectedVariant,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);

    return _InfoCard(
      title: context.tr('variant'),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children:
            variants.map((variant) {
              final selected = selectedVariant?.id == variant.id;
              final disabled = variant.stock <= 0;
              final label =
                  variant.sku.trim().isNotEmpty ? variant.sku : variant.name;
              return Semantics(
                button: true,
                selected: selected,
                enabled: !disabled,
                child: GestureDetector(
                  onTap: disabled ? null : () => onChanged(variant),
                  child: AnimatedScale(
                    duration: AppDesign.motion(context, AppDesign.slow),
                    curve: AppDesign.spring,
                    scale: selected ? 1.05 : 1,
                    child: AnimatedContainer(
                      duration: AppDesign.motion(context, AppDesign.normal),
                      curve: AppDesign.curve,
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: selected ? AppDesign.brandGradient() : null,
                        color:
                            selected ? null : AppDesign.surfaceMuted(context),
                        borderRadius: BorderRadius.circular(
                          AppDesign.radiusPill,
                        ),
                        boxShadow:
                            selected ? AppDesign.brandShadow(alpha: .3) : null,
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color:
                              selected
                                  ? ColorManager.onPrimary
                                  : disabled
                                  ? muted
                                  : strong,
                          fontSize: 14,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          decoration:
                              disabled ? TextDecoration.lineThrough : null,
                          decorationColor: muted,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onChanged;

  const _QuantitySelector({
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final max = maxQuantity <= 0 ? 1 : maxQuantity;
    final strong = AppDesign.strongText(context);

    return _InfoCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr('quantity'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: strong,
              ),
            ),
          ),
          Container(
            height: 50,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppDesign.surfaceMuted(context),
              borderRadius: BorderRadius.circular(AppDesign.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _QuantityButton(
                  icon: AppIconName.minus,
                  label: '-',
                  enabled: quantity > 1,
                  filled: false,
                  onTap: () => onChanged(quantity - 1),
                ),
                SizedBox(
                  width: 40,
                  child: AnimatedSwitcher(
                    duration: AppDesign.motion(context, AppDesign.normal),
                    transitionBuilder:
                        (child, animation) => ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        ),
                    child: Text(
                      quantity.toString(),
                      key: ValueKey(quantity),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: strong,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                _QuantityButton(
                  icon: AppIconName.plus,
                  label: '+',
                  enabled: quantity < max,
                  filled: true,
                  onTap: () => onChanged(quantity + 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final AppIconName icon;
  final String label;
  final bool enabled;
  final bool filled;
  final VoidCallback onTap;

  const _QuantityButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final showFill = filled && enabled;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: AppDesign.motion(context, AppDesign.normal),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: showFill ? AppDesign.brandGradient() : null,
            color: showFill ? null : AppDesign.surface(context),
          ),
          child: AppIcon(
            icon,
            size: 13,
            color:
                showFill
                    ? ColorManager.onPrimary
                    : AppDesign.strongText(
                      context,
                    ).withValues(alpha: enabled ? 1 : .3),
          ),
        ),
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  final ProductModel product;

  const _DescriptionCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final description = product.localizedDescription(
      context.locale.languageCode,
    );
    return _InfoCard(
      title: context.tr('product_details'),
      child: Text(
        description.trim().isEmpty ? '-' : description,
        style: TextStyle(
          fontSize: 15,
          height: 1.7,
          color: AppDesign.mutedText(context),
        ),
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard();

  @override
  Widget build(BuildContext context) {
    if (AppStorage.appSettings == null) return const SizedBox.shrink();

    final isShippingFree = AppStorage.isShippingFree;
    final warrantyPeriod = AppStorage.warrantyPeriod?.trim() ?? '';
    final returnPeriod = AppStorage.returnPeriod?.trim() ?? '';

    return _InfoCard(
      title: context.tr('important_notes'),
      child: Column(
        children: [
          _NoteRow(
            icon: AppIconName.delivery,
            label: context.tr(
              isShippingFree ? 'free_shipping' : 'paid_shipping',
            ),
          ),
          if (warrantyPeriod.isNotEmpty) ...[
            const SizedBox(height: 12),
            _NoteRow(
              iconData: Icons.verified_rounded,
              label: context.tr(
                'warranty_period',
                namedArgs: {'period': warrantyPeriod},
              ),
            ),
          ],
          if (returnPeriod.isNotEmpty) ...[
            const SizedBox(height: 12),
            _NoteRow(
              icon: AppIconName.returnPolicy,
              label: context.tr(
                'return_period',
                namedArgs: {'period': returnPeriod},
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  final AppIconName? icon;
  final IconData? iconData;
  final String label;

  const _NoteRow({this.icon, this.iconData, required this.label})
    : assert(icon != null || iconData != null);

  @override
  Widget build(BuildContext context) {
    final accent = AppDesign.accentText(context);
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppDesign.softSurface(context),
            borderRadius: BorderRadius.circular(AppDesign.radiusSm),
          ),
          child:
              icon != null
                  ? AppIcon(icon!, size: 20, color: accent)
                  : Icon(iconData, size: 20, color: accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.45,
              color: AppDesign.strongText(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _AttributesCard extends StatelessWidget {
  final List<ProductAttributeModel> attributes;

  const _AttributesCard({required this.attributes});

  @override
  Widget build(BuildContext context) {
    final muted = AppDesign.mutedText(context);
    final strong = AppDesign.strongText(context);

    return _InfoCard(
      title: context.tr('specifications'),
      child: Column(
        children: [
          for (var i = 0; i < attributes.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: i.isEven ? AppDesign.surfaceMuted(context) : null,
                borderRadius: BorderRadius.circular(AppDesign.radiusSm),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      attributes[i].localizedName(context.locale.languageCode),
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      attributes[i].value,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: strong,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BranchStockCard extends StatelessWidget {
  final List<ProductBranchStockModel> branchStock;

  const _BranchStockCard({required this.branchStock});

  @override
  Widget build(BuildContext context) {
    final strong = AppDesign.strongText(context);

    return _InfoCard(
      title: context.tr('branch_availability'),
      child: Column(
        children:
            branchStock.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppDesign.softSurface(context),
                        borderRadius: BorderRadius.circular(AppDesign.radiusSm),
                      ),
                      child: AppIcon(
                        AppIconName.storefront,
                        size: 20,
                        color: AppDesign.accentText(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.branchName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: strong,
                        ),
                      ),
                    ),
                    Text(
                      item.availableQuantity.toString(),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: strong,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}

/// Content block card with optional title.
class _InfoCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const _InfoCard({this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDesign.space16),
      child: GlassContainer(
        padding: const EdgeInsets.all(AppDesign.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title?.trim().isNotEmpty ?? false) ...[
              Semantics(
                header: true,
                child: Text(
                  title!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppDesign.strongText(context),
                  ),
                ),
              ),
              const SizedBox(height: AppDesign.space12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final ProductModel product;
  final ProductVariantModel? selectedVariant;
  final int quantity;
  final ValueChanged<ProductModel> onAdded;

  const _BottomActions({
    super.key,
    required this.product,
    required this.selectedVariant,
    required this.quantity,
    required this.onAdded,
  });

  @override
  Widget build(BuildContext context) {
    final price = selectedVariant?.price ?? product.price;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
        child: GlassContainer(
          frosted: true,
          borderRadius: AppDesign.radiusPill,
          fillAlpha: .9,
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 8),
          child: BlocBuilder<CartCubit, CartState>(
            builder: (context, cartState) {
              final isInCart = cartState.containsProduct(product);
              final loading = cartState.status == CartStatus.loading;

              return Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('price'),
                        style: TextStyle(
                          color: AppDesign.mutedText(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AnimatedNumber(
                        value: price,
                        format:
                            (value) =>
                                '${formatPrice(value)} ${AppStorage.currency}',
                        style: TextStyle(
                          color: AppDesign.strongText(context),
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child:
                        isInCart
                            ? ButtonWidget(
                              title: context.tr('added_to_cart'),
                              icon: const Icon(Icons.check_rounded),
                              colorButton: ColorManager.successColor,
                              onTap: null,
                            )
                            : ButtonWidget(
                              title: loading ? true : context.tr('add_to_cart'),
                              icon: AppIcon(
                                AppIconName.cart,
                                size: 20,
                                color: ColorManager.onPrimary,
                              ),
                              shine: true,
                              onTap: () => _addToCart(context, product),
                            ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _addToCart(BuildContext context, ProductModel product) async {
    if (!await requireAuth(context, messageKey: 'auth_required_cart_message')) {
      return;
    }
    if (!context.mounted) return;
    if (product.variants.isNotEmpty && selectedVariant == null) {
      showMessage(context.tr('select_variant'), value: false);
      return;
    }
    final cartProduct =
        selectedVariant != null
            ? product.copyForVariant(selectedVariant!)
            : product;
    final added = await context.read<CartCubit>().addProduct(
      cartProduct,
      productVariantId: selectedVariant?.id,
      quantity: quantity,
    );
    if (added) onAdded(cartProduct);
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: _RoundSvgAction(
              tooltip: context.tr('back'),
              onTap: () => Navigator.maybePop(context),
              child: DirectionalBackIcon(
                color: AppDesign.strongText(context),
                size: 16,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.tr('product_load_error_title'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppDesign.strongText(context),
                    ),
                  ),
                  ErrorRetryState(
                    message: context.tr('product_load_error_message'),
                    onRetry: onRetry,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Celebration card shown after a successful add-to-cart: the check pops
/// with a particle burst.
class _AddedToCartOverlay extends StatefulWidget {
  final bool visible;
  final ProductModel product;

  const _AddedToCartOverlay({required this.visible, required this.product});

  @override
  State<_AddedToCartOverlay> createState() => _AddedToCartOverlayState();
}

class _AddedToCartOverlayState extends State<_AddedToCartOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDesign.slow,
    reverseDuration: AppDesign.normal,
  );
  late final Animation<double> _scale = Tween(begin: .85, end: 1.0).animate(
    CurvedAnimation(
      parent: _controller,
      curve: AppDesign.spring,
      reverseCurve: Curves.easeInCubic,
    ),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  bool _burst = false;

  @override
  void didUpdateWidget(covariant _AddedToCartOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;
    final reduceMotion = AppDesign.reduceMotion(context);
    if (widget.visible) {
      HapticFeedback.mediumImpact();
      reduceMotion ? _controller.value = 1 : _controller.forward(from: 0);
      _burst = false;
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) setState(() => _burst = true);
      });
    } else {
      reduceMotion ? _controller.value = 0 : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productName = widget.product.localizedName(
      context.locale.languageCode,
    );
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);
    final success =
        AppDesign.isDark(context)
            ? const Color(0xff47CD89)
            : ColorManager.successColor;

    return IgnorePointer(
      child: Material(
        type: MaterialType.transparency,
        child: FadeTransition(
          opacity: _fade,
          child: Container(
            color: Colors.black.withValues(alpha: .4),
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ScaleTransition(
                    scale: _scale,
                    child: Semantics(
                      liveRegion: true,
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 380),
                        padding: const EdgeInsets.all(AppDesign.space24),
                        decoration: BoxDecoration(
                          color: AppDesign.surface(context),
                          borderRadius: BorderRadius.circular(
                            AppDesign.radiusXl,
                          ),
                          boxShadow: AppDesign.softShadow(context, alpha: .16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BurstOnActivate(
                              active: _burst && widget.visible,
                              color: success,
                              size: 92,
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: success,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: success.withValues(alpha: .4),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 36,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDesign.space8),
                            Text(
                              context.tr('cart_success_title'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: strong,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.tr('cart_success_message'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: muted,
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: AppDesign.space16),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppDesign.surfaceMuted(context),
                                borderRadius: BorderRadius.circular(
                                  AppDesign.radiusLg,
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppDesign.radiusSm,
                                    ),
                                    child: product_card.ProductImage(
                                      product: widget.product,
                                      height: 56,
                                      width: 56,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          productName,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            height: 1.3,
                                            color: strong,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          context.tr('cart_success_ready'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: success,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
