import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/press_scale.dart';
import 'package:tulip/core/widgets/sheet_handle.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/account/account_components.dart';
import 'package:tulip/screen/widget/item_product.dart' as product_card;
import 'package:tulip/utils/global_function/number_format.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

String priceLabel(num value) => '${formatPrice(value)} ${AppStorage.currency}';

/// Gradient header + body used by every smart shopping screen.
class ToolsScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget body;
  final Widget? floatingActionButton;

  const ToolsScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.trailing,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: Column(
        children: [
          AccountHeaderShell(
            title: title,
            subtitle: subtitle,
            canBack: true,
            trailing: trailing,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Round translucent button that sits in [AccountHeaderShell.trailing].
class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: .16),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: AppDesign.minTouchTarget,
            height: AppDesign.minTouchTarget,
            child: Icon(icon, color: ColorManager.onPrimary, size: 21),
          ),
        ),
      ),
    );
  }
}

/// Compact product row: thumbnail, name, price, optional extra line and a
/// trailing action. Tapping opens the product details.
class ToolProductRow extends StatelessWidget {
  final ProductModel product;
  final Widget? subtitle;
  final Widget? trailing;

  const ToolProductRow({
    super.key,
    required this.product,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () => ToWithFade(AppRoutes.productDetails, arguments: product),
      child: Container(
        padding: const EdgeInsets.all(AppDesign.space12),
        decoration: AppDesign.cardDecoration(context),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDesign.radiusSm),
              child: product_card.ProductImage(
                product: product,
                height: 68,
                width: 68,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: AppDesign.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.localizedName(context.locale.languageCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppDesign.strongText(context),
                    ),
                  ),
                  const SizedBox(height: AppDesign.space4),
                  subtitle ??
                      Text(
                        priceLabel(product.price),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppDesign.accentText(context),
                        ),
                      ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppDesign.space8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Simple centered message with an icon, used when a tool has no data yet.
class ToolEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ToolEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                gradient: AppDesign.brandGradient(),
                borderRadius: BorderRadius.circular(AppDesign.radiusLg),
                boxShadow: AppDesign.brandShadow(alpha: .35),
              ),
              child: Icon(icon, size: 38, color: ColorManager.onPrimary),
            ),
            const SizedBox(height: AppDesign.space24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppDesign.strongText(context),
              ),
            ),
            const SizedBox(height: AppDesign.space8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.55,
                color: AppDesign.mutedText(context),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppDesign.space24),
              ButtonWidget(title: actionLabel, onTap: onAction, shine: true),
            ],
          ],
        ),
      ),
    );
  }
}

/// Asks for a shopping list name. Returns the trimmed name or `null`.
Future<String?> showListNameDialog(
  BuildContext context, {
  String initialName = '',
}) async {
  final controller = TextEditingController(text: initialName);
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      void submit() {
        final value = controller.text.trim();
        if (value.isNotEmpty) Navigator.pop(dialogContext, value);
      }

      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesign.radiusLg),
        ),
        title: Text(
          dialogContext.tr(
            initialName.isEmpty ? 'new_shopping_list' : 'rename_list',
          ),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => submit(),
          decoration: AppDesign.inputDecoration(
            dialogContext,
            hintText: dialogContext.tr('list_name_hint'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.tr('cancel')),
          ),
          TextButton(
            onPressed: submit,
            child: Text(
              dialogContext.tr('save'),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      );
    },
  );
  controller.dispose();
  return name;
}

/// Bottom sheet with every shopping list as a checkbox, plus "new list".
Future<void> showAddToListSheet(BuildContext context, ProductModel product) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
            builder: (context, state) {
              final cubit = context.read<ShoppingToolsCubit>();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: SheetHandle()),
                  const SizedBox(height: AppDesign.space16),
                  Text(
                    context.tr('add_to_list'),
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppDesign.strongText(context),
                    ),
                  ),
                  const SizedBox(height: AppDesign.space12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * .45,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final list in state.lists)
                          CheckboxListTile(
                            value: list.contains(product.id),
                            activeColor: ColorManager.primaryStrong,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              list.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              context.tr(
                                'items_count',
                                args: ['${list.products.length}'],
                              ),
                            ),
                            onChanged:
                                (_) => cubit.toggleInList(list.id, product),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesign.space8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDesign.radiusPill,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.tr('new_shopping_list')),
                    onPressed: () async {
                      final name = await showListNameDialog(context);
                      if (name == null) return;
                      final list = await cubit.createList(name);
                      await cubit.toggleInList(list.id, product);
                      showMessage('added_to_list', value: true);
                    },
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
}
