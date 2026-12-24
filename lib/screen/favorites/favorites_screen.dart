import 'package:tulip/controller/favorites_cubit.dart';
import 'package:tulip/controller/favorites_state.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/entrance_fade.dart';
import 'package:tulip/screen/widget/app_bar_widget.dart';
import 'package:tulip/screen/widget/empty_state.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/screen/widget/item_product.dart';
import 'package:tulip/utils/services/grid_view_custom.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && AppStorage.isLogin) {
        context.read<FavoritesCubit>().loadWishlist();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!AppStorage.isLogin) {
      return Scaffold(
        body: Column(
          children: [
            const AppBarWidget(search: true),
            Expanded(
              child: EmptyState(
                icon: AppIconName.heartOutline,
                message: context.tr('auth_required_wishlist_message'),
                actionLabel: context.tr('login'),
                onAction:
                    () => requireAuth(
                      context,
                      messageKey: 'auth_required_wishlist_message',
                    ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          const AppBarWidget(search: true),
          Expanded(
            child: BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, state) {
                if (state.status == FavoritesStatus.loading) {
                  return const Padding(
                    padding: EdgeInsets.only(top: AppDesign.space16),
                    child: ProductGridShimmer(),
                  );
                }

                if (state.status == FavoritesStatus.failure) {
                  return ErrorRetryState(
                    center: true,
                    message: context.tr(state.errorMessage ?? 'unable_to_load'),
                    onRetry:
                        () => context.read<FavoritesCubit>().loadWishlist(),
                  );
                }

                final products = state.products;
                if (products.isEmpty) {
                  return RefreshIndicator(
                    color: ColorManager.primaryColor,
                    onRefresh:
                        () => context.read<FavoritesCubit>().loadWishlist(),
                    child: LayoutBuilder(
                      builder:
                          (context, constraints) => SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: constraints.maxHeight,
                              child: EmptyState(
                                icon: AppIconName.heartOutline,
                                title: context.tr('my_wishlist'),
                                message: context.tr('favorites_empty'),
                              ),
                            ),
                          ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: ColorManager.primaryColor,
                  onRefresh:
                      () => context.read<FavoritesCubit>().loadWishlist(),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        sliver: SliverToBoxAdapter(
                          child: _WishlistHeader(count: products.length),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                                crossAxisCount: 2,
                                crossAxisSpacing: AppDesign.space12,
                                mainAxisSpacing: AppDesign.space12,
                                height: kProductGridCellHeight,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (_, index) => FadeSlideIn(
                              index: index % 12,
                              child: ItemProduct(
                                product: products[index],
                                discount: products[index].hasDiscount,
                              ),
                            ),
                            childCount: products.length,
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

class _WishlistHeader extends StatelessWidget {
  final int count;

  const _WishlistHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.tr('my_wishlist'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppDesign.strongText(context),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          context
              .tr('items_saved_for_later')
              .replaceFirst('{count}', count.toString()),
          style: TextStyle(fontSize: 14, color: AppDesign.mutedText(context)),
        ),
      ],
    );
  }
}
