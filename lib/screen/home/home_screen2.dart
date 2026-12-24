import 'dart:async';

import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/ad_banner_model.dart';
import 'package:tulip/core/models/category_model.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/core/widgets/press_scale.dart';
import 'package:tulip/controller/home_cubit.dart';
import 'package:tulip/controller/home_state.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/product/all_product.dart';
import 'package:tulip/screen/tools/home_tools_sections.dart';
import 'package:tulip/screen/widget/app_bar_widget.dart';
import 'package:tulip/screen/widget/category_icon.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/screen/widget/item_product.dart';
import 'package:tulip/screen/widget/section_header.dart';
import 'package:tulip/utils/services/grid_view_custom.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen2 extends StatefulWidget {
  const HomeScreen2({super.key});

  @override
  State<HomeScreen2> createState() => _HomeScreen2State();
}

class _HomeScreen2State extends State<HomeScreen2> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeCubit>().loadHome();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          AppBarWidget(
            search: true,
            filter: true,
            onTapFilter:
                () => ToWithFade(
                  AppRoutes.allProduct,
                  arguments: const AllProductScreenArgs(showBackButton: true),
                ),
            onSearch: (value) {
              ToWithFade(
                AppRoutes.allProduct,
                arguments: AllProductScreenArgs(initialQuery: value),
              );
            },
          ),
          Expanded(
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state.status == HomeStatus.loading) {
                  return const _HomeShimmer();
                }
                if (state.status == HomeStatus.failure) {
                  return ErrorRetryState(
                    center: true,
                    message: context.tr(state.errorMessage ?? 'unable_to_load'),
                    onRetry: () => context.read<HomeCubit>().loadHome(),
                  );
                }

                final deals =
                    state.popularProducts
                        .where((product) => product.hasDiscount)
                        .toList();

                return RefreshIndicator(
                  color: ColorManager.primaryStrong,
                  onRefresh: () => context.read<HomeCubit>().loadHome(),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      if (state.ads.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 28),
                            child: Reveal(
                              child: _AdBannerCarousel(ads: state.ads),
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Reveal(
                          index: 1,
                          child: SectionHeader(
                            title: context.tr('category'),
                            actionLabel: context.tr('all_categories'),
                            onAction: () => ToWithFade(AppRoutes.categories),
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 14)),
                      SliverToBoxAdapter(
                        child: _CategoryRail(categories: state.categories),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      const SliverToBoxAdapter(
                        child: Reveal(index: 2, child: SmartShoppingBanner()),
                      ),
                      const SliverToBoxAdapter(child: RecentlyViewedRail()),
                      if (deals.isNotEmpty) ...[
                        const SliverToBoxAdapter(child: SizedBox(height: 28)),
                        SliverToBoxAdapter(
                          child: _DealsSection(products: deals),
                        ),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: 28)),
                      SliverToBoxAdapter(
                        child: SectionHeader(
                          title: context.tr('popular_products'),
                          actionLabel: context.tr('see_all'),
                          onAction:
                              () => ToWithFade(
                                AppRoutes.allProduct,
                                arguments: AllProductScreenArgs(),
                              ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 14)),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                                crossAxisCount: 2,
                                crossAxisSpacing: AppDesign.space12,
                                mainAxisSpacing: AppDesign.space16,
                                height: kProductGridCellHeight,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (_, index) => Reveal(
                              index: index % 6,
                              child: ItemProduct(
                                product: state.popularProducts[index],
                                discount:
                                    state.popularProducts[index].hasDiscount,
                              ),
                            ),
                            childCount: state.popularProducts.length,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Auto-playing banner carousel: neighbors shrink, the image drifts
/// (parallax) as you swipe, autoplay pauses while the user drags.
class _AdBannerCarousel extends StatefulWidget {
  final List<AdBannerModel> ads;

  const _AdBannerCarousel({required this.ads});

  @override
  State<_AdBannerCarousel> createState() => _AdBannerCarouselState();
}

class _AdBannerCarouselState extends State<_AdBannerCarousel> {
  final _controller = PageController(viewportFraction: .88);
  Timer? _timer;
  int _page = 0;
  bool _userDragging = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartAutoplay();
  }

  void _restartAutoplay() {
    _timer?.cancel();
    if (widget.ads.length < 2 || AppDesign.reduceMotion(context)) return;
    _timer = Timer.periodic(const Duration(milliseconds: 4500), (_) {
      if (!mounted || _userDragging || !_controller.hasClients) return;
      final next = (_page + 1) % widget.ads.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ads = widget.ads;

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null) {
                _userDragging = true;
              } else if (notification is ScrollEndNotification) {
                _userDragging = false;
              }
              return false;
            },
            child: PageView.builder(
              controller: _controller,
              itemCount: ads.length,
              onPageChanged: (value) => setState(() => _page = value),
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    var delta = 0.0;
                    if (_controller.hasClients &&
                        _controller.position.haveDimensions) {
                      delta = (_controller.page ?? 0) - index;
                    } else {
                      delta = (_page - index).toDouble();
                    }
                    final scale = (1 - delta.abs() * .08).clamp(.9, 1.0);
                    return Transform.scale(
                      scale: scale,
                      child: _AdBannerCard(ad: ads[index], parallax: delta),
                    );
                  },
                );
              },
            ),
          ),
        ),
        if (ads.length > 1) ...[
          const SizedBox(height: AppDesign.space12),
          _PageDots(count: ads.length, index: _page),
        ],
      ],
    );
  }
}

class _AdBannerCard extends StatelessWidget {
  final AdBannerModel ad;
  final double parallax;

  const _AdBannerCard({required this.ad, required this.parallax});

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode == 'ar' ? 'ar' : 'en';
    final text = ad.localizedText(lang);
    final subtext = ad.localizedSubtext(lang);
    final buttonTitle = ad.localizedButtonTitle(lang);
    final hasCopy =
        text.isNotEmpty || subtext.isNotEmpty || buttonTitle.isNotEmpty;

    return Semantics(
      button: true,
      label: text.isNotEmpty ? text : null,
      child: PressScale(
        onTap: () => _openAdLink(context, ad.link),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDesign.radiusXl),
            boxShadow: AppDesign.softShadow(context, alpha: .12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDesign.radiusXl),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: AppDesign.surfaceMuted(context),
                  child: Transform.translate(
                    offset: Offset(parallax * 40, 0),
                    child: Transform.scale(
                      scale: 1.15,
                      child: Image.network(
                        ad.image,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: AppDesign.brandGradient(),
                              ),
                              child: Center(
                                child: AppIcon(
                                  AppIconName.storefront,
                                  size: 40,
                                  color: ColorManager.onPrimary,
                                ),
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
                if (hasCopy)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [
                          Colors.black.withValues(alpha: .66),
                          Colors.black.withValues(alpha: .0),
                        ],
                        stops: const [0, .9],
                      ),
                    ),
                  ),
                if (hasCopy)
                  Padding(
                    padding: const EdgeInsets.all(AppDesign.space20),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: .7,
                        alignment: AlignmentDirectional.centerStart,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (text.isNotEmpty)
                              Text(
                                text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  height: 1.2,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            if (subtext.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                subtext,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .92),
                                  fontSize: 13.5,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            if (buttonTitle.isNotEmpty) ...[
                              const SizedBox(height: AppDesign.space12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(
                                    AppDesign.radiusPill,
                                  ),
                                ),
                                child: Text(
                                  buttonTitle,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: ColorManager.primaryStrong,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  final int count;
  final int index;

  const _PageDots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    final duration = AppDesign.motion(context, AppDesign.slow);

    return Semantics(
      label: '${index + 1} / $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: duration,
              curve: AppDesign.spring,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 7,
              width: i == index ? 26 : 7,
              decoration: BoxDecoration(
                gradient: i == index ? AppDesign.brandGradient() : null,
                color: i == index ? null : AppDesign.borderColor(context),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

void _openAdLink(BuildContext context, String link) {
  final trimmed = link.trim();
  if (trimmed.isEmpty) return;

  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    launchUrl(Uri.parse(trimmed), mode: LaunchMode.externalApplication);
    return;
  }

  ToWithFade(AppRoutes.allProduct, arguments: AllProductScreenArgs());
}

class _CategoryRail extends StatelessWidget {
  final List<CategoryModel> categories;

  const _CategoryRail({required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppDesign.gutter),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = categories[index];
          final name = category.localizedName(context.locale.languageCode);
          return Reveal(
            index: index,
            axis: Axis.horizontal,
            rise: .3,
            child: Semantics(
              button: true,
              label: name,
              excludeSemantics: true,
              child: PressScale(
                scaleTo: .9,
                onTap: () {
                  ToWithFade(
                    AppRoutes.allProduct,
                    arguments: AllProductScreenArgs(categoryId: category.id),
                  );
                },
                child: SizedBox(
                  width: 74,
                  child: Column(
                    children: [
                      Container(
                        height: 70,
                        width: 70,
                        decoration: BoxDecoration(
                          color: AppDesign.surface(context),
                          shape: BoxShape.circle,
                          boxShadow: AppDesign.softShadow(context, alpha: .07),
                        ),
                        padding: const EdgeInsets.all(5),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppDesign.softSurface(context),
                          ),
                          alignment: Alignment.center,
                          child: CategoryIcon(category: category, size: 44),
                        ),
                      ),
                      const SizedBox(height: AppDesign.space8),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: AppDesign.strongText(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tinted band with a flame badge and a rail of discounted products.
class _DealsSection extends StatelessWidget {
  final List<ProductModel> products;

  const _DealsSection({required this.products});

  @override
  Widget build(BuildContext context) {
    final flame = Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xffF04438), Color(0xffC01048)],
        ),
      ),
      child: const Icon(
        Icons.local_fire_department_rounded,
        color: Colors.white,
        size: 21,
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppDesign.softSurface(context),
            AppDesign.softSurface(context).withValues(alpha: 0),
          ],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDesign.gutter),
            child: Row(
              children: [
                AppDesign.reduceMotion(context)
                    ? flame
                    : FloatingBob(distance: 4, child: flame),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      context.tr('discounted_products'),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: AppDesign.strongText(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: kProductGridCellHeight,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppDesign.gutter),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder:
                  (_, index) => Reveal(
                    index: index,
                    axis: Axis.horizontal,
                    child: ItemProduct(
                      product: products[index],
                      discount: true,
                      hero: false,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton that mirrors the real layout: banner, category bubbles, cards.
class _HomeShimmer extends StatelessWidget {
  const _HomeShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppDesign.gutter,
        0,
        AppDesign.gutter,
        AppDesign.space32,
      ),
      children: [
        ShimmerBox(
          width: double.infinity,
          height: 180,
          borderRadius: BorderRadius.circular(AppDesign.radiusXl),
        ),
        const SizedBox(height: AppDesign.space32),
        const ShimmerBox(width: 120, height: 20),
        const SizedBox(height: 14),
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              ShimmerBox(
                width: 70,
                height: 70,
                borderRadius: BorderRadius.circular(35),
              ),
              if (i < 3) const SizedBox(width: 14),
            ],
          ],
        ),
        const SizedBox(height: AppDesign.space32),
        const ShimmerBox(width: 160, height: 20),
        const SizedBox(height: 14),
        Row(
          children: [
            for (var i = 0; i < 2; i++) ...[
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: kProductGridCellHeight,
                  borderRadius: BorderRadius.circular(AppDesign.radiusLg),
                ),
              ),
              if (i == 0) const SizedBox(width: AppDesign.space12),
            ],
          ],
        ),
      ],
    );
  }
}
