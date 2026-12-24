import 'package:tulip/controller/categories_cubit.dart';
import 'package:tulip/controller/categories_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/category_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/entrance_fade.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/product/all_product.dart';
import 'package:tulip/screen/widget/app_bar_widget.dart';
import 'package:tulip/screen/widget/category_icon.dart';
import 'package:tulip/screen/widget/empty_state.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/screen/widget/section_header.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 120,
  mainAxisExtent: 148,
  crossAxisSpacing: AppDesign.space12,
  mainAxisSpacing: AppDesign.space12,
);

class AllCategoriesScreen extends StatefulWidget {
  const AllCategoriesScreen({super.key});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<CategoriesCubit>().loadFirstPage();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      context.read<CategoriesCubit>().loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBarWidget(search: false, canBack: true),
          Expanded(
            child: BlocBuilder<CategoriesCubit, CategoriesState>(
              builder: (context, state) {
                return RefreshIndicator(
                  color: ColorManager.primaryColor,
                  onRefresh:
                      () => context.read<CategoriesCubit>().loadFirstPage(),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        sliver: SliverToBoxAdapter(
                          child: ListingHeader(
                            title: context.tr('all_categories'),
                            subtitle: context.tr('discover_all_categories'),
                            countLabel:
                                state.status == CategoriesStatus.success &&
                                        state.categories.isNotEmpty
                                    ? context
                                        .tr('showing_categories')
                                        .replaceFirst(
                                          '{count}',
                                          state.categories.length.toString(),
                                        )
                                    : null,
                          ),
                        ),
                      ),
                      if (state.status == CategoriesStatus.loading)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          sliver: SliverGrid(
                            gridDelegate: _gridDelegate,
                            delegate: SliverChildBuilderDelegate(
                              (_, __) => ShimmerBox(
                                width: double.infinity,
                                height: double.infinity,
                                borderRadius: BorderRadius.circular(
                                  AppDesign.radiusLg,
                                ),
                              ),
                              childCount: 12,
                            ),
                          ),
                        )
                      else if (state.status == CategoriesStatus.failure)
                        SliverToBoxAdapter(
                          child: ErrorRetryState(
                            message: context.tr(
                              state.errorMessage ?? 'unable_to_load',
                            ),
                            onRetry:
                                () =>
                                    context
                                        .read<CategoriesCubit>()
                                        .loadFirstPage(),
                          ),
                        )
                      else if (state.categories.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: EmptyState(
                              icon: AppIconName.storefront,
                              message: context.tr('no_categories_found'),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                          sliver: SliverGrid(
                            gridDelegate: _gridDelegate,
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                if (index >= state.categories.length) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                return FadeSlideIn(
                                  index: index % 12,
                                  child: _CategoryCard(
                                    category: state.categories[index],
                                  ),
                                );
                              },
                              childCount:
                                  state.categories.length +
                                  (state.loadingMore ? 1 : 0),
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

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;

  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final name = category.localizedName(context.locale.languageCode);

    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      child: Material(
        color: AppDesign.surface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesign.radiusLg),
          side: AppDesign.softBorder(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            ToWithFade(
              AppRoutes.allProduct,
              arguments: AllProductScreenArgs(categoryId: category.id),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: Column(
              children: [
                CategoryIcon(category: category, size: 52),
                const SizedBox(height: 10),
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: AppDesign.strongText(context),
                  ),
                ),
                if (category.productsCount > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    context
                        .tr('products_count')
                        .replaceFirst(
                          '{count}',
                          category.productsCount.toString(),
                        ),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppDesign.mutedText(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
