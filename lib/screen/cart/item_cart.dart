import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/models/cart_item_model.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_dialog.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/glass_container.dart';
import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ItemCart extends StatelessWidget {
  final CartItemModel item;

  const ItemCart({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen:
          (previous, current) =>
              previous.removingProductId != current.removingProductId ||
              previous.updatingProductId != current.updatingProductId,
      builder: (context, state) {
        final isRemoving = state.removingProductId == item.operationId;
        final isUpdating = state.updatingProductId == item.operationId;
        final busy = isRemoving || isUpdating;
        final muted = AppDesign.mutedText(context);
        final strong = AppDesign.strongText(context);

        final errorColor = Theme.of(context).colorScheme.error;
        return Dismissible(
          key: ValueKey('dismiss-${item.operationId}'),
          direction: busy ? DismissDirection.none : DismissDirection.endToStart,
          // Confirm, then let the cubit remove the row (the widget is never
          // dismissed from the tree directly).
          confirmDismiss: (_) async {
            await _confirmRemoveProduct(context);
            return false;
          },
          background: Container(
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsetsDirectional.only(end: 28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  errorColor.withValues(alpha: .0),
                  errorColor.withValues(alpha: .9),
                ],
              ),
              borderRadius: BorderRadius.circular(AppDesign.radiusLg),
            ),
            child: const AppIcon(
              AppIconName.delete,
              size: 24,
              color: Colors.white,
            ),
          ),
          child: AnimatedScale(
            duration: AppDesign.motion(context, AppDesign.normal),
            scale: isRemoving ? .96 : 1,
            child: AnimatedOpacity(
              duration: AppDesign.motion(context, AppDesign.normal),
              opacity: isRemoving ? .5 : 1,
              child: GlassContainer(
                child: Padding(
                  padding: const EdgeInsets.all(AppDesign.space16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ItemImage(item: item),
                      const SizedBox(width: AppDesign.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      item.product.localizedName(
                                        context.locale.languageCode,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        height: 1.3,
                                        fontWeight: FontWeight.w600,
                                        color: strong,
                                      ),
                                    ),
                                  ),
                                ),
                                _RemoveButton(
                                  loading: isRemoving,
                                  onTap:
                                      busy
                                          ? null
                                          : () =>
                                              _confirmRemoveProduct(context),
                                ),
                              ],
                            ),
                            if (item.variantDescription?.trim().isNotEmpty ??
                                false) ...[
                              Text(
                                item.variantDescription!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, color: muted),
                              ),
                              const SizedBox(height: 2),
                            ],
                            Text(
                              '${context.tr('individual_price')}: '
                              '${item.product.price.toStringAsFixed(2)} '
                              '${AppStorage.currency}',
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                            const SizedBox(height: AppDesign.space12),
                            Row(
                              children: [
                                _QuantityStepper(
                                  quantity: item.quantity,
                                  updating: isUpdating,
                                  onDecrease:
                                      busy
                                          ? null
                                          : () => context
                                              .read<CartCubit>()
                                              .decreaseQuantity(
                                                item.operationId,
                                              ),
                                  onIncrease:
                                      busy
                                          ? null
                                          : () => context
                                              .read<CartCubit>()
                                              .increaseQuantity(
                                                item.operationId,
                                              ),
                                ),
                                const Spacer(),
                                Semantics(
                                  label: context.tr('total_price'),
                                  child: Text(
                                    '${item.totalPrice.toStringAsFixed(2)} '
                                    '${AppStorage.currency}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: strong,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }

  Future<void> _confirmRemoveProduct(BuildContext context) async {
    final cartCubit = context.read<CartCubit>();
    final productName = item.product.localizedName(context.locale.languageCode);
    final confirmed = await showAppConfirmDialog(
      context,
      svgIcon: AppIconName.delete,
      title: context.tr('remove_cart_item_title'),
      message: context.tr(
        'remove_cart_item_message',
        namedArgs: {'product': productName},
      ),
      confirmText: context.tr('remove'),
      cancelText: context.tr('cancel'),
      destructive: true,
    );

    if (confirmed == true) {
      cartCubit.removeProduct(item.operationId);
    }
  }
}

class _ItemImage extends StatelessWidget {
  final CartItemModel item;

  const _ItemImage({required this.item});

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Padding(
      padding: const EdgeInsets.all(18),
      child: Image.asset('assets/images/app_logo.png', fit: BoxFit.contain),
    );

    return Container(
      width: 88,
      height: 88,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppDesign.surfaceMuted(context),
        borderRadius: BorderRadius.circular(AppDesign.radiusMd),
      ),
      child:
          item.product.hasNetworkImage
              ? Image.network(
                item.product.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback(),
              )
              : Image.asset(
                item.product.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback(),
              ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  final bool loading;
  final VoidCallback? onTap;

  const _RemoveButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final muted = AppDesign.mutedText(context);
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: context.tr('remove'),
        onPressed: onTap,
        icon:
            loading
                ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: muted,
                  ),
                )
                : AppIcon(AppIconName.delete, size: 18, color: muted),
      ),
    );
  }
}

/// Pill-shaped `- qty +` control with 40px buttons.
class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final bool updating;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  const _QuantityStepper({
    required this.quantity,
    required this.updating,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final strong = AppDesign.strongText(context);

    Widget stepButton(AppIconName icon, VoidCallback? onTap, String label) {
      return Semantics(
        button: true,
        label: label,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: SizedBox(
            width: 40,
            height: 40,
            child: AppIcon(
              icon,
              size: 12,
              color: onTap == null ? strong.withValues(alpha: .35) : strong,
            ),
          ),
        ),
      );
    }

    return Container(
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppDesign.borderColor(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          stepButton(AppIconName.minus, onDecrease, '-'),
          SizedBox(
            width: 32,
            child: Center(
              child:
                  updating
                      ? SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: strong,
                        ),
                      )
                      : Text(
                        '$quantity',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: strong,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
            ),
          ),
          stepButton(AppIconName.plus, onIncrease, '+'),
        ],
      ),
    );
  }
}
