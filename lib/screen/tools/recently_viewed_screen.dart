import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/tools/tools_components.dart';
import 'package:tulip/screen/widget/item_product.dart';
import 'package:tulip/utils/services/grid_view_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecentlyViewedScreen extends StatelessWidget {
  const RecentlyViewedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolsScaffold(
      title: context.tr('recently_viewed'),
      subtitle: context.tr('recently_viewed_description'),
      trailing: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
        builder: (context, state) {
          if (state.recentlyViewed.isEmpty) return const SizedBox.shrink();
          return HeaderIconButton(
            icon: Icons.delete_sweep_outlined,
            tooltip: context.tr('clear_all'),
            onTap:
                () => context.read<ShoppingToolsCubit>().clearRecentlyViewed(),
          );
        },
      ),
      body: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
        builder: (context, state) {
          if (state.recentlyViewed.isEmpty) {
            return ToolEmptyState(
              icon: Icons.history_rounded,
              title: context.tr('recently_viewed_empty_title'),
              message: context.tr('recently_viewed_empty_message'),
              actionLabel: context.tr('browse_products'),
              onAction: () => ToWithFade(AppRoutes.allProduct),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppDesign.space12,
                  mainAxisSpacing: AppDesign.space16,
                  height: kProductGridCellHeight,
                ),
            itemCount: state.recentlyViewed.length,
            itemBuilder:
                (_, index) => Reveal(
                  index: index % 6,
                  child: ItemProduct(
                    product: state.recentlyViewed[index],
                    discount: state.recentlyViewed[index].hasDiscount,
                  ),
                ),
          );
        },
      ),
    );
  }
}
