import 'package:tulip/controller/categories_cubit.dart';
import 'package:tulip/controller/categories_state.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/category_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_dialog.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/directional_arrow_icon.dart';
import 'package:tulip/core/widgets/sheet_handle.dart';
import 'package:tulip/screen/widget/category_icon.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Values a [FilterSheet] can produce. Any field left untouched by the
/// user stays `null` and must not be sent as a query parameter.
class ProductFilterValues {
  final String? categoryId;
  final double? minRating;
  final double? minPrice;
  final double? maxPrice;

  const ProductFilterValues({
    this.categoryId,
    this.minRating,
    this.minPrice,
    this.maxPrice,
  });
}

const double _kFilterPriceFloor = 1;
const double _kFilterPriceCeil = 2000;

Future<void> showProductFilterSheet(
  BuildContext context, {
  required ProductFilterValues initial,
  required ValueChanged<ProductFilterValues> onApply,
  required VoidCallback onReset,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder:
        (_) =>
            FilterSheet(initial: initial, onApply: onApply, onReset: onReset),
  );
}

class FilterSheet extends StatefulWidget {
  final ProductFilterValues initial;
  final ValueChanged<ProductFilterValues> onApply;
  final VoidCallback onReset;

  const FilterSheet({
    super.key,
    required this.initial,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String? categoryId;
  String? categoryName;
  double? minRating;
  late RangeValues priceRange;

  @override
  void initState() {
    super.initState();
    categoryId = widget.initial.categoryId;
    minRating = widget.initial.minRating;
    priceRange = RangeValues(
      widget.initial.minPrice ?? _kFilterPriceFloor,
      widget.initial.maxPrice ?? _kFilterPriceCeil,
    );
  }

  bool get _priceIsFiltered =>
      priceRange.start > _kFilterPriceFloor ||
      priceRange.end < _kFilterPriceCeil;

  void _reset() {
    setState(() {
      categoryId = null;
      categoryName = null;
      minRating = null;
      priceRange = const RangeValues(_kFilterPriceFloor, _kFilterPriceCeil);
    });
    widget.onReset();
    Navigator.pop(context);
  }

  void _apply() {
    widget.onApply(
      ProductFilterValues(
        categoryId: categoryId,
        minRating: minRating,
        minPrice: _priceIsFiltered ? priceRange.start : null,
        maxPrice: _priceIsFiltered ? priceRange.end : null,
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _openCategoryDialog() async {
    final category = await showDialog<CategoryModel>(
      context: context,
      builder: (_) => const _CategoryPickerDialog(),
    );
    if (category == null || !mounted) return;
    setState(() {
      categoryId = category.id;
      categoryName = category.localizedName(context.locale.languageCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const SheetHandle(),
            _header(context),
            Divider(height: 1, color: AppDesign.borderColor(context)),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section(
                      title: context.tr('product_category'),
                      child: _categorySelector(context),
                    ),
                    _section(
                      title: context.tr('rating'),
                      child: _ratingSelector(context),
                    ),
                    _section(
                      title: context.tr('price_range'),
                      child: _priceRangeSelector(context),
                      last: true,
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: AppDesign.borderColor(context)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: ButtonWidget(title: context.tr('apply'), onTap: _apply),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr('search_filters'),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppDesign.strongText(context),
              ),
            ),
          ),
          TextButton(onPressed: _reset, child: Text(context.tr('reset'))),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.pop(context),
            icon: AppIcon(
              AppIconName.close,
              size: 16,
              color: AppDesign.strongText(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required Widget child,
    bool last = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppDesign.strongText(context),
              ),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _categorySelector(BuildContext context) {
    final selected = categoryId != null;
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);

    return Material(
      color:
          selected
              ? AppDesign.softSurface(context)
              : AppDesign.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.radiusMd),
        side: BorderSide(
          color:
              selected
                  ? ColorManager.primaryColor
                  : AppDesign.borderColor(context),
          width: selected ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openCategoryDialog,
        child: SizedBox(
          height: AppDesign.controlHeight,
          child: Row(
            children: [
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  categoryName ?? context.tr('all_categories'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: strong,
                  ),
                ),
              ),
              if (selected)
                IconButton(
                  tooltip: context.tr('reset'),
                  onPressed:
                      () => setState(() {
                        categoryId = null;
                        categoryName = null;
                      }),
                  icon: AppIcon(AppIconName.close, size: 14, color: strong),
                )
              else
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: AppIcon(
                    AppIconName.chevronDown,
                    size: 12,
                    color: muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// "N+ stars" choices as a row of equal chips.
  Widget _ratingSelector(BuildContext context) {
    final strong = AppDesign.strongText(context);

    return Row(
      children: List.generate(5, (index) {
        final value = (index + 1).toDouble();
        final selected = minRating == value;
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: index < 4 ? 8 : 0),
            child: Semantics(
              button: true,
              selected: selected,
              label: '${index + 1}+',
              child: Material(
                color:
                    selected
                        ? AppDesign.softSurface(context)
                        : AppDesign.surface(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDesign.radiusMd),
                  side: BorderSide(
                    color:
                        selected
                            ? ColorManager.primaryColor
                            : AppDesign.borderColor(context),
                    width: selected ? 1.6 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap:
                      () => setState(() {
                        minRating = minRating == value ? null : value;
                      }),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${index + 1}+',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color: strong,
                          ),
                        ),
                        const SizedBox(width: 3),
                        AppIcon(
                          AppIconName.starFilled,
                          size: 13,
                          color: ColorManager.ratingStarColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _priceRangeSelector(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _priceBox(priceRange.start.round())),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: DirectionalNextIcon(
                size: 12,
                color: AppDesign.mutedText(context),
              ),
            ),
            Expanded(child: _priceBox(priceRange.end.round())),
          ],
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: priceRange,
          min: _kFilterPriceFloor,
          max: _kFilterPriceCeil,
          onChanged: (values) => setState(() => priceRange = values),
        ),
      ],
    );
  }

  Widget _priceBox(int amount) {
    return Container(
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppDesign.surfaceMuted(context),
        borderRadius: BorderRadius.circular(AppDesign.radiusMd),
      ),
      child: Text(
        '$amount ${AppStorage.currency}',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppDesign.strongText(context),
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _CategoryPickerDialog extends StatefulWidget {
  const _CategoryPickerDialog();

  @override
  State<_CategoryPickerDialog> createState() => _CategoryPickerDialogState();
}

class _CategoryPickerDialogState extends State<_CategoryPickerDialog> {
  final _scrollController = ScrollController();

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
    if (position.pixels >= position.maxScrollExtent - 120) {
      context.read<CategoriesCubit>().loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strong = AppDesign.strongText(context);
    final border = AppDesign.borderColor(context);

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: appDialogShape(),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .62,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('all_categories'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: strong,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: AppIcon(AppIconName.close, size: 16, color: strong),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: border),
            Expanded(
              child: BlocBuilder<CategoriesCubit, CategoriesState>(
                builder: (context, state) {
                  if (state.status == CategoriesStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.status == CategoriesStatus.failure) {
                    return Center(
                      child: TextButton(
                        onPressed:
                            () =>
                                context.read<CategoriesCubit>().loadFirstPage(),
                        child: Text(context.tr('retry')),
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: _scrollController,
                    itemCount:
                        state.categories.length + (state.loadingMore ? 1 : 0),
                    separatorBuilder:
                        (_, __) => Divider(
                          height: 1,
                          indent: 68,
                          endIndent: 16,
                          color: border,
                        ),
                    itemBuilder: (context, index) {
                      if (index >= state.categories.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final category = state.categories[index];
                      return InkWell(
                        onTap: () => Navigator.pop(context, category),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 60),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              CategoryIcon(category: category, size: 40),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  category.localizedName(
                                    context.locale.languageCode,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: strong,
                                  ),
                                ),
                              ),
                              DirectionalNextIcon(
                                size: 12,
                                color: AppDesign.mutedText(context),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
