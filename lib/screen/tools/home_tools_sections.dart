import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/core/widgets/press_scale.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/widget/item_product.dart';
import 'package:tulip/screen/widget/section_header.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Home entry point to the smart shopping tools. Calls out price drops on
/// watched products when there are any.
class SmartShoppingBanner extends StatelessWidget {
  const SmartShoppingBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
      buildWhen:
          (previous, current) =>
              previous.priceWatches != current.priceWatches ||
              previous.lists != current.lists,
      builder: (context, state) {
        final drops = state.droppedWatches.length;
        final onBrand = ColorManager.onPrimary;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDesign.gutter),
          child: PressScale(
            onTap:
                () => ToWithFade(
                  drops > 0 ? AppRoutes.priceWatch : AppRoutes.smartShopping,
                ),
            child: Container(
              padding: const EdgeInsets.all(AppDesign.space16),
              decoration: BoxDecoration(
                gradient: AppDesign.brandGradient(),
                borderRadius: BorderRadius.circular(AppDesign.radiusLg),
                boxShadow: AppDesign.brandShadow(alpha: .28),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      drops > 0
                          ? Icons.trending_down_rounded
                          : Icons.auto_awesome_rounded,
                      color: onBrand,
                    ),
                  ),
                  const SizedBox(width: AppDesign.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          drops > 0
                              ? context.tr(
                                'price_drops_count',
                                args: ['$drops'],
                              )
                              : context.tr('smart_shopping'),
                          style: TextStyle(
                            color: onBrand,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          drops > 0
                              ? context.tr('price_drops_banner_message')
                              : context.tr('smart_shopping_banner_message'),
                          style: TextStyle(
                            color: onBrand.withValues(alpha: .9),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: onBrand),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Horizontal rail of the products the shopper opened most recently.
class RecentlyViewedRail extends StatelessWidget {
  const RecentlyViewedRail({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
      buildWhen:
          (previous, current) =>
              previous.recentlyViewed != current.recentlyViewed,
      builder: (context, state) {
        if (state.recentlyViewed.isEmpty) return const SizedBox.shrink();
        final products = state.recentlyViewed.take(10).toList();
        return Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Column(
            children: [
              SectionHeader(
                title: context.tr('recently_viewed'),
                actionLabel: context.tr('see_all'),
                onAction: () => ToWithFade(AppRoutes.recentlyViewed),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: kProductGridCellHeight,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesign.gutter,
                  ),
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
                          discount: products[index].hasDiscount,
                          hero: false,
                        ),
                      ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
