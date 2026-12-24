import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/tools/tools_components.dart';
import 'package:tulip/screen/widget/item_product.dart' as product_card;
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Side-by-side comparison of up to three products, using live details from
/// the store API and highlighting the best value in each row.
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final Map<String, ProductModel> _fresh = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final items = context.read<ShoppingToolsCubit>().state.compare;
    if (items.isEmpty) return;
    setState(() => _loading = true);
    final repository = MockCatalogRepository();
    await Future.wait(
      items.map((item) async {
        try {
          final product = await repository.getProductById(item.id);
          if (product != null) _fresh[item.id] = product;
        } catch (_) {
          // Fall back to the stored snapshot.
        }
      }),
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ToolsScaffold(
      title: context.tr('compare_products'),
      subtitle: context.tr('compare_description'),
      trailing: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
        builder: (context, state) {
          if (state.compare.isEmpty) return const SizedBox.shrink();
          return HeaderIconButton(
            icon: Icons.delete_sweep_outlined,
            tooltip: context.tr('clear_all'),
            onTap: () => context.read<ShoppingToolsCubit>().clearCompare(),
          );
        },
      ),
      body: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
        builder: (context, state) {
          if (state.compare.isEmpty) {
            return ToolEmptyState(
              icon: Icons.compare_arrows_rounded,
              title: context.tr('compare_empty_title'),
              message: context.tr('compare_empty_message'),
              actionLabel: context.tr('browse_products'),
              onAction: () => ToWithFade(AppRoutes.allProduct),
            );
          }
          final products = [
            for (final item in state.compare) _fresh[item.id] ?? item,
          ];
          return Column(
            children: [
              if (_loading) const LinearProgressIndicator(minHeight: 3),
              Expanded(child: _CompareTable(products: products)),
            ],
          );
        },
      ),
    );
  }
}

class _CompareTable extends StatelessWidget {
  final List<ProductModel> products;

  const _CompareTable({required this.products});

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final lowestPrice = products
        .map((product) => product.price)
        .reduce((a, b) => a < b ? a : b);
    final bestRating = products
        .map((product) => product.rating)
        .reduce((a, b) => a > b ? a : b);

    // Union of attribute names across all products, in first-seen order.
    final attributeNames = <String>[];
    for (final product in products) {
      for (final attribute in product.attributes) {
        final name =
            lang == 'ar' && attribute.nameAr.isNotEmpty
                ? attribute.nameAr
                : attribute.name;
        if (!attributeNames.contains(name)) attributeNames.add(name);
      }
    }
    String? attributeValue(ProductModel product, String name) {
      for (final attribute in product.attributes) {
        final label =
            lang == 'ar' && attribute.nameAr.isNotEmpty
                ? attribute.nameAr
                : attribute.name;
        if (label == name) return attribute.value;
      }
      return null;
    }

    final rows = <_CompareRowData>[
      _CompareRowData(
        label: context.tr('price'),
        values: [for (final p in products) priceLabel(p.price)],
        best: [
          for (final p in products)
            products.length > 1 && (p.price - lowestPrice).abs() < 0.0001,
        ],
      ),
      _CompareRowData(
        label: context.tr('discount'),
        values: [
          for (final p in products)
            p.hasDiscount ? '${p.discountPercent}%' : '—',
        ],
      ),
      _CompareRowData(
        label: context.tr('rating'),
        values: [
          for (final p in products)
            p.rating > 0
                ? '${p.rating.toStringAsFixed(1)} ★ (${p.reviewCount})'
                : '—',
        ],
        best: [
          for (final p in products)
            products.length > 1 && bestRating > 0 && p.rating == bestRating,
        ],
      ),
      _CompareRowData(
        label: context.tr('availability'),
        values: [
          for (final p in products)
            p.stock > 0 ? context.tr('in_stock') : context.tr('out_of_stock'),
        ],
      ),
      _CompareRowData(
        label: context.tr('brand'),
        values: [
          for (final p in products) p.brandName.isEmpty ? '—' : p.brandName,
        ],
      ),
      _CompareRowData(
        label: context.tr('category'),
        values: [
          for (final p in products)
            p.categoryName.isEmpty ? '—' : p.categoryName,
        ],
      ),
      _CompareRowData(
        label: context.tr('options'),
        values: [
          for (final p in products)
            p.variants.isEmpty ? '—' : '${p.variants.length}',
        ],
      ),
      for (final name in attributeNames)
        _CompareRowData(
          label: name,
          values: [for (final p in products) attributeValue(p, name) ?? '—'],
        ),
    ];

    final columnWidth = ((MediaQuery.of(context).size.width - 32 - 96) /
            products.length)
        .clamp(110.0, 180.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          decoration: AppDesign.cardDecoration(context),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 96),
                  for (final product in products)
                    _ProductHeader(product: product, width: columnWidth),
                ],
              ),
              for (var i = 0; i < rows.length; i++)
                _CompareRow(
                  data: rows[i],
                  columnWidth: columnWidth,
                  shaded: i.isEven,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductHeader extends StatelessWidget {
  final ProductModel product;
  final double width;

  const _ProductHeader({required this.product, required this.width});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap:
                      () => ToWithFade(
                        AppRoutes.productDetails,
                        arguments: product,
                      ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppDesign.radiusSm),
                    child: product_card.ProductImage(
                      product: product,
                      height: width - 16,
                      width: width - 16,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: Material(
                    color: Colors.black.withValues(alpha: .45),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap:
                          () => context
                              .read<ShoppingToolsCubit>()
                              .removeFromCompare(product.id),
                      child: const Padding(
                        padding: EdgeInsets.all(5),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              product.localizedName(context.locale.languageCode),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppDesign.strongText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareRowData {
  final String label;
  final List<String> values;
  final List<bool> best;

  const _CompareRowData({
    required this.label,
    required this.values,
    this.best = const [],
  });
}

class _CompareRow extends StatelessWidget {
  final _CompareRowData data;
  final double columnWidth;
  final bool shaded;

  const _CompareRow({
    required this.data,
    required this.columnWidth,
    required this.shaded,
  });

  @override
  Widget build(BuildContext context) {
    final success =
        AppDesign.isDark(context)
            ? const Color(0xff47CD89)
            : ColorManager.successColor;
    return Container(
      color: shaded ? AppDesign.surfaceMuted(context) : null,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
              child: Text(
                data.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppDesign.mutedText(context),
                ),
              ),
            ),
          ),
          for (var i = 0; i < data.values.length; i++)
            SizedBox(
              width: columnWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  children: [
                    Text(
                      data.values[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color:
                            i < data.best.length && data.best[i]
                                ? success
                                : AppDesign.strongText(context),
                      ),
                    ),
                    if (i < data.best.length && data.best[i])
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          context.tr('best_value'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: success,
                          ),
                        ),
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
