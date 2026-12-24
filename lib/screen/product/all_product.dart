import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/entrance_fade.dart';
import 'package:tulip/core/widgets/glass_container.dart';
import 'package:tulip/controller/products_cubit.dart';
import 'package:tulip/controller/products_state.dart';
import 'package:tulip/screen/filter/filter_screen.dart';
import 'package:tulip/screen/widget/app_bar_widget.dart';
import 'package:tulip/screen/widget/empty_state.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/screen/widget/item_product.dart';
import 'package:tulip/screen/widget/section_header.dart';
import 'package:tulip/utils/services/grid_view_custom.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Arguments for the single unified product-listing screen. Used for all
/// products, category browsing, search, filtering, and any combination of
/// these — there is no separate search/category/filter results screen.
class AllProductScreenArgs {
  final String? categoryId;
  final String? initialQuery;
  final bool showBackButton;

  const AllProductScreenArgs({
    this.categoryId,
    this.initialQuery,
    this.showBackButton = true,
  });
}

class AllProductScreen extends StatefulWidget {
  final bool showBackButton;
  final String? categoryId;
  final String? initialQuery;

  const AllProductScreen({
    super.key,
    this.showBackButton = false,
    this.categoryId,
    this.initialQuery,
  });

  @override
  State<AllProductScreen> createState() => _AllProductScreenState();
}

class _AllProductScreenState extends State<AllProductScreen> {
  final _scrollController = ScrollController();
  late final TextEditingController searchController;
  late final ProductsCubit _productsCubit;
  bool _filtersCleaned = false;

  @override
  void initState() {
    super.initState();
    _productsCubit = context.read<ProductsCubit>();
    final initialQuery = widget.initialQuery?.trim();
    searchController = TextEditingController(text: initialQuery ?? '');
    _scrollController.addListener(_onScroll);
    if (widget.categoryId?.trim().isNotEmpty ?? false) {
      _productsCubit.loadCategoryProducts(
        widget.categoryId!.trim(),
        query: initialQuery,
      );
    } else {
      _productsCubit.loadAllProducts(query: initialQuery);
    }
  }

  @override
  void dispose() {
    _cleanFilters();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    searchController.dispose();
    super.dispose();
  }

  void _cleanFilters() {
    if (_filtersCleaned) return;
    _filtersCleaned = true;
    _productsCubit.resetFilters();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 260) {
      context.read<ProductsCubit>().loadNextPage();
    }
  }

  void _openFilterSheet() {
    final state = _productsCubit.state;
    showProductFilterSheet(
      context,
      initial: ProductFilterValues(
        categoryId: state.categoryId,
        minRating: state.minRating,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
      ),
      onApply:
          (values) => _productsCubit.applyFilters(
            categoryId: values.categoryId,
            minRating: values.minRating,
            minPrice: values.minPrice,
            maxPrice: values.maxPrice,
          ),
      onReset: () => _productsCubit.applyFilters(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _cleanFilters();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GlassBackground(
          child: Column(
            children: [
              BlocBuilder<ProductsCubit, ProductsState>(
                buildWhen:
                    (previous, current) =>
                        previous.hasActiveFilters != current.hasActiveFilters,
                builder:
                    (context, state) => AppBarWidget(
                      search: true,
                      filter: true,
                      filterActive: state.hasActiveFilters,
                      canBack: widget.showBackButton,
                      controller: searchController,
                      onSearch: (value) => _productsCubit.search(value),
                      onChanged: (value) {
                        if (value.trim().isEmpty) _productsCubit.search('');
                      },
                      onTapFilter: _openFilterSheet,
                    ),
              ),
              Expanded(
                child: BlocBuilder<ProductsCubit, ProductsState>(
                  builder: (context, state) {
                    final count = state.products.length;

                    return RefreshIndicator(
                      color: ColorManager.primaryColor,
                      onRefresh:
                          () => context.read<ProductsCubit>().loadProducts(),
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            sliver: SliverToBoxAdapter(
                              child: ListingHeader(
                                title: context.tr('shop_all_products'),
                                subtitle: context.tr('discover_all_products'),
                                countLabel:
                                    state.status == ProductsStatus.success
                                        ? context
                                            .tr('showing_products')
                                            .replaceFirst(
                                              '{count}',
                                              count.toString(),
                                            )
                                        : null,
                              ),
                            ),
                          ),
                          if (state.status == ProductsStatus.loading)
                            const SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 32),
                                child: ProductGridShimmer(),
                              ),
                            )
                          else if (state.status == ProductsStatus.failure)
                            SliverToBoxAdapter(
                              child: ErrorRetryState(
                                message: context.tr(
                                  state.errorMessage ??
                                      'unable_to_load_products',
                                ),
                                onRetry:
                                    () =>
                                        context
                                            .read<ProductsCubit>()
                                            .loadProducts(),
                              ),
                            )
                          else if (state.products.isEmpty)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 24),
                                child: EmptyState(
                                  icon: AppIconName.search,
                                  message: context.tr('no_matching_products'),
                                ),
                              ),
                            )
                          else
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
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  final product = state.products[index];
                                  return FadeSlideIn(
                                    index: index % 12,
                                    child: ItemProduct(
                                      product: product,
                                      discount: product.hasDiscount,
                                    ),
                                  );
                                }, childCount: state.products.length),
                              ),
                            ),
                          if (state.loadingMore)
                            const SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                child: Center(
                                  child: CircularProgressIndicator(),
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
        ),
      ),
    );
  }
}
