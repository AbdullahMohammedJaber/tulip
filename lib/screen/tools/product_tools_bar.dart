import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/press_scale.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/tools/tools_components.dart';
import 'package:tulip/utils/fcm/fcm.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Row of smart shopping actions on the product details screen:
/// price-drop alert, save to a shopping list, and add to compare.
class ProductToolsBar extends StatelessWidget {
  final ProductModel product;

  const ProductToolsBar({super.key, required this.product});

  Future<void> _toggleWatch(BuildContext context) async {
    final watching = await context.read<ShoppingToolsCubit>().toggleWatch(
      product,
    );
    if (watching) {
      // The alert is delivered as a local notification.
      await NotificationService().requestNotificationPermissionIfNeeded();
    }
    showMessage(
      watching ? 'price_watch_started' : 'price_watch_stopped',
      value: true,
    );
  }

  Future<void> _toggleCompare(BuildContext context) async {
    final result = await context.read<ShoppingToolsCubit>().toggleCompare(
      product,
    );
    switch (result) {
      case CompareResult.added:
        if (!context.mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(context.tr('added_to_compare')),
            action: SnackBarAction(
              label: context.tr('view'),
              onPressed: () => ToWithFade(AppRoutes.compare),
            ),
          ),
        );
      case CompareResult.removed:
        showMessage('removed_from_compare', value: true);
      case CompareResult.full:
        if (!context.mounted) return;
        showMessage(
          context.tr(
            'compare_full',
            args: ['${ShoppingToolsState.maxCompare}'],
          ),
          value: false,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.only(top: AppDesign.space16),
          child: Row(
            children: [
              Expanded(
                child: _ToolButton(
                  icon:
                      state.isWatching(product.id)
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                  label: context.tr('price_alert'),
                  active: state.isWatching(product.id),
                  onTap: () => _toggleWatch(context),
                ),
              ),
              const SizedBox(width: AppDesign.space8),
              Expanded(
                child: _ToolButton(
                  icon:
                      state.isInAnyList(product.id)
                          ? Icons.playlist_add_check_rounded
                          : Icons.playlist_add_rounded,
                  label: context.tr('save_to_list'),
                  active: state.isInAnyList(product.id),
                  onTap: () => showAddToListSheet(context, product),
                ),
              ),
              const SizedBox(width: AppDesign.space8),
              Expanded(
                child: _ToolButton(
                  icon: Icons.compare_arrows_rounded,
                  label: context.tr('compare'),
                  active: state.isComparing(product.id),
                  onTap: () => _toggleCompare(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppDesign.accentText(context);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: PressScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDesign.motion(context, AppDesign.normal),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            gradient: active ? AppDesign.brandGradient() : null,
            color: active ? null : AppDesign.surfaceMuted(context),
            borderRadius: BorderRadius.circular(AppDesign.radiusMd),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: active ? ColorManager.onPrimary : accent,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color:
                      active
                          ? ColorManager.onPrimary
                          : AppDesign.strongText(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
