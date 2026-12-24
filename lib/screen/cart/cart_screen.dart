import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_dialog.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/screen/cart/card_total_cart.dart';
import 'package:tulip/screen/cart/item_cart.dart';
import 'package:tulip/screen/widget/app_bar_widget.dart';
import 'package:tulip/screen/widget/empty_state.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartScreen extends StatefulWidget {
  final bool showBackButton;

  const CartScreen({super.key, this.showBackButton = false});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    if (AppStorage.isLogin) {
      context.read<CartCubit>().loadCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppStorage.isLogin) {
      return Scaffold(
        body: Column(
          children: [
            AppBarWidget(search: false, canBack: widget.showBackButton),
            Expanded(
              child: EmptyState(
                icon: AppIconName.lock,
                message: context.tr('auth_required_view_cart_message'),
                actionLabel: context.tr('login'),
                onAction:
                    () => requireAuth(
                      context,
                      messageKey: 'auth_required_view_cart_message',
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
          AppBarWidget(search: false, canBack: widget.showBackButton),
          Expanded(
            child: BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                if (state.status == CartStatus.loading && state.items.isEmpty) {
                  return const _CartLoadingState();
                }
                if (state.items.isEmpty) {
                  return EmptyState(
                    icon: AppIconName.cart,
                    message: context.tr('cart_empty'),
                  );
                }
                return RefreshIndicator(
                  color: ColorManager.primaryStrong,
                  onRefresh: () => context.read<CartCubit>().loadCart(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    children: [
                      _CartHeader(
                        count: state.items.length,
                        isClearing: state.isClearingCart,
                        onClearCart: () => _confirmClearCart(context),
                      ),
                      const SizedBox(height: AppDesign.space12),
                      for (var i = 0; i < state.items.length; i++)
                        Padding(
                          key: ValueKey(state.items[i].operationId),
                          padding: const EdgeInsets.only(
                            bottom: AppDesign.space12,
                          ),
                          child: Reveal(
                            index: i,
                            child: ItemCart(item: state.items[i]),
                          ),
                        ),
                      const SizedBox(height: AppDesign.space4),
                      Reveal(
                        index: state.items.length,
                        child: const CartTotalCard(),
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

  Future<void> _confirmClearCart(BuildContext context) async {
    final cartCubit = context.read<CartCubit>();
    final confirmed = await showAppConfirmDialog(
      context,
      svgIcon: AppIconName.delete,
      title: context.tr('clear_cart_confirm_title'),
      message: context.tr('clear_cart_confirm_message'),
      confirmText: context.tr('clear_cart'),
      cancelText: context.tr('cancel'),
      destructive: true,
    );

    if (confirmed == true) {
      await cartCubit.clearAllItems();
    }
  }
}

class _CartHeader extends StatelessWidget {
  final int count;
  final bool isClearing;
  final VoidCallback onClearCart;

  const _CartHeader({
    required this.count,
    required this.isClearing,
    required this.onClearCart,
  });

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: context.tr('cart'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppDesign.strongText(context),
                  ),
                ),
                TextSpan(
                  text: '  ($count)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppDesign.mutedText(context),
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          onPressed: isClearing ? null : onClearCart,
          style: TextButton.styleFrom(foregroundColor: errorColor),
          icon:
              isClearing
                  ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: errorColor,
                    ),
                  )
                  : AppIcon(AppIconName.delete, size: 18, color: errorColor),
          label: Text(context.tr('clear_cart')),
        ),
      ],
    );
  }
}

class _CartLoadingState extends StatelessWidget {
  const _CartLoadingState();

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDesign.radiusLg);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          ShimmerBox(width: double.infinity, height: 40, borderRadius: radius),
          const SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 260, borderRadius: radius),
          const SizedBox(height: 16),
          ShimmerBox(width: double.infinity, height: 220, borderRadius: radius),
        ],
      ),
    );
  }
}
