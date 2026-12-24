import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_dialog.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/core/widgets/press_scale.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/tools/tools_components.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShoppingListsScreen extends StatelessWidget {
  const ShoppingListsScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final name = await showListNameDialog(context);
    if (name == null || !context.mounted) return;
    await context.read<ShoppingToolsCubit>().createList(name);
  }

  @override
  Widget build(BuildContext context) {
    return ToolsScaffold(
      title: context.tr('shopping_lists'),
      subtitle: context.tr('shopping_lists_description'),
      trailing: HeaderIconButton(
        icon: Icons.add_rounded,
        tooltip: context.tr('new_shopping_list'),
        onTap: () => _create(context),
      ),
      body: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
        builder: (context, state) {
          if (state.lists.isEmpty) {
            return ToolEmptyState(
              icon: Icons.checklist_rounded,
              title: context.tr('shopping_lists_empty_title'),
              message: context.tr('shopping_lists_empty_message'),
              actionLabel: context.tr('new_shopping_list'),
              onAction: () => _create(context),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: state.lists.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder:
                (_, index) => Reveal(
                  index: index,
                  child: _ListCard(list: state.lists[index]),
                ),
          );
        },
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final ShoppingListModel list;

  const _ListCard({required this.list});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap:
          () => ToWithFade(AppRoutes.shoppingListDetails, arguments: list.id),
      child: Container(
        padding: const EdgeInsets.all(AppDesign.space16),
        decoration: AppDesign.cardDecoration(context),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppDesign.softSurface(context),
                borderRadius: BorderRadius.circular(AppDesign.radiusMd),
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                color: AppDesign.accentText(context),
              ),
            ),
            const SizedBox(width: AppDesign.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    list.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppDesign.strongText(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${context.tr('items_count', args: ['${list.products.length}'])}'
                    ' · ${priceLabel(list.estimatedTotal)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppDesign.mutedText(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppDesign.mutedText(context),
              textDirection: Directionality.of(context),
            ),
          ],
        ),
      ),
    );
  }
}

class ShoppingListDetailsScreen extends StatefulWidget {
  final String listId;

  const ShoppingListDetailsScreen({super.key, required this.listId});

  @override
  State<ShoppingListDetailsScreen> createState() =>
      _ShoppingListDetailsScreenState();
}

class _ShoppingListDetailsScreenState extends State<ShoppingListDetailsScreen> {
  bool _addingAll = false;

  Future<void> _rename(ShoppingListModel list) async {
    final name = await showListNameDialog(context, initialName: list.name);
    if (name == null || !mounted) return;
    await context.read<ShoppingToolsCubit>().renameList(list.id, name);
  }

  Future<void> _delete(ShoppingListModel list) async {
    final confirmed = await showAppConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: context.tr('delete_list_title'),
      message: context.tr('delete_list_message', args: [list.name]),
      confirmText: context.tr('delete'),
      cancelText: context.tr('cancel'),
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    await context.read<ShoppingToolsCubit>().deleteList(list.id);
    if (mounted) Navigator.maybePop(context);
  }

  /// Adds every list item to the cart using live product data. Items that
  /// need a variant choice or are out of stock are skipped and reported.
  Future<void> _addAllToCart(ShoppingListModel list) async {
    if (!await requireAuth(context, messageKey: 'auth_required_cart_message')) {
      return;
    }
    if (!mounted) return;
    setState(() => _addingAll = true);
    final cart = context.read<CartCubit>();
    final repository = MockCatalogRepository();
    var added = 0;
    var skipped = 0;
    for (final item in list.products) {
      try {
        final product = await repository.getProductById(item.id) ?? item;
        if (product.stock <= 0) {
          skipped++;
          continue;
        }
        if (product.variants.length > 1) {
          skipped++;
          continue;
        }
        if (cart.containsProduct(product)) continue;
        final variant =
            product.variants.length == 1 ? product.variants.first : null;
        final ok = await cart.addProduct(
          variant != null ? product.copyForVariant(variant) : product,
          productVariantId: variant?.id,
        );
        if (ok) added++;
      } catch (_) {
        skipped++;
      }
    }
    if (!mounted) return;
    setState(() => _addingAll = false);
    showMessage(
      context.tr('list_added_to_cart', args: ['$added', '$skipped']),
      value: added > 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
      builder: (context, state) {
        final list = state.listById(widget.listId);
        if (list == null) {
          return ToolsScaffold(
            title: context.tr('shopping_lists'),
            body: const SizedBox.shrink(),
          );
        }
        return ToolsScaffold(
          title: list.name,
          subtitle:
              '${context.tr('items_count', args: ['${list.products.length}'])}'
              ' · ${context.tr('estimated_total')}: ${priceLabel(list.estimatedTotal)}',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeaderIconButton(
                icon: Icons.edit_outlined,
                tooltip: context.tr('rename_list'),
                onTap: () => _rename(list),
              ),
              const SizedBox(width: 8),
              HeaderIconButton(
                icon: Icons.delete_outline_rounded,
                tooltip: context.tr('delete'),
                onTap: () => _delete(list),
              ),
            ],
          ),
          body:
              list.products.isEmpty
                  ? ToolEmptyState(
                    icon: Icons.add_shopping_cart_rounded,
                    title: context.tr('list_empty_title'),
                    message: context.tr('list_empty_message'),
                    actionLabel: context.tr('browse_products'),
                    onAction: () => ToWithFade(AppRoutes.allProduct),
                  )
                  : Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          itemCount: list.products.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, index) {
                            final product = list.products[index];
                            return Reveal(
                              index: index,
                              child: ToolProductRow(
                                product: product,
                                trailing: IconButton(
                                  tooltip: context.tr('remove'),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: AppDesign.mutedText(context),
                                  ),
                                  onPressed:
                                      () => context
                                          .read<ShoppingToolsCubit>()
                                          .toggleInList(list.id, product),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child:
                              _addingAll
                                  ? SizedBox(
                                    height: AppDesign.controlHeight,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: ColorManager.primaryStrong,
                                      ),
                                    ),
                                  )
                                  : ButtonWidget(
                                    title: context.tr('add_all_to_cart'),
                                    shine: true,
                                    onTap: () => _addAllToCart(list),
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
