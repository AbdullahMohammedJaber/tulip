import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/core/widgets/press_scale.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/tools/tools_components.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Hub for the smart shopping tools with a live summary of each one.
class SmartShoppingScreen extends StatefulWidget {
  const SmartShoppingScreen({super.key});

  @override
  State<SmartShoppingScreen> createState() => _SmartShoppingScreenState();
}

class _SmartShoppingScreenState extends State<SmartShoppingScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ShoppingToolsCubit>().refreshWatches();
  }

  @override
  Widget build(BuildContext context) {
    return ToolsScaffold(
      title: context.tr('smart_shopping'),
      subtitle: context.tr('smart_shopping_subtitle'),
      body: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
        builder: (context, state) {
          final dropped = state.droppedWatches.length;
          final tools = [
            _ToolCardData(
              icon: Icons.trending_down_rounded,
              title: context.tr('price_watch'),
              description: context.tr('price_watch_description'),
              stat:
                  dropped > 0
                      ? context.tr('price_drops_count', args: ['$dropped'])
                      : context.tr(
                        'watching_count',
                        args: ['${state.priceWatches.length}'],
                      ),
              highlight: dropped > 0,
              onTap: () => ToWithFade(AppRoutes.priceWatch),
            ),
            _ToolCardData(
              icon: Icons.checklist_rounded,
              title: context.tr('shopping_lists'),
              description: context.tr('shopping_lists_description'),
              stat: context.tr('lists_count', args: ['${state.lists.length}']),
              onTap: () => ToWithFade(AppRoutes.shoppingLists),
            ),
            _ToolCardData(
              icon: Icons.compare_arrows_rounded,
              title: context.tr('compare_products'),
              description: context.tr('compare_description'),
              stat: context.tr(
                'compare_count',
                args: [
                  '${state.compare.length}',
                  '${ShoppingToolsState.maxCompare}',
                ],
              ),
              onTap: () => ToWithFade(AppRoutes.compare),
            ),
            _ToolCardData(
              icon: Icons.history_rounded,
              title: context.tr('recently_viewed'),
              description: context.tr('recently_viewed_description'),
              stat: context.tr(
                'items_count',
                args: ['${state.recentlyViewed.length}'],
              ),
              onTap: () => ToWithFade(AppRoutes.recentlyViewed),
            ),
            _ToolCardData(
              icon: Icons.insights_rounded,
              title: context.tr('spending_insights'),
              description: context.tr('spending_insights_description'),
              stat: context.tr('from_your_orders'),
              onTap: () async {
                if (!await requireAuth(
                  context,
                  messageKey: 'auth_required_message',
                )) {
                  return;
                }
                ToWithFade(AppRoutes.spendingInsights);
              },
            ),
          ];

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: tools.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder:
                (_, index) =>
                    Reveal(index: index, child: _ToolCard(data: tools[index])),
          );
        },
      ),
    );
  }
}

class _ToolCardData {
  final IconData icon;
  final String title;
  final String description;
  final String stat;
  final bool highlight;
  final VoidCallback onTap;

  const _ToolCardData({
    required this.icon,
    required this.title,
    required this.description,
    required this.stat,
    required this.onTap,
    this.highlight = false,
  });
}

class _ToolCard extends StatelessWidget {
  final _ToolCardData data;

  const _ToolCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final accent = AppDesign.accentText(context);
    final successColor =
        AppDesign.isDark(context)
            ? const Color(0xff47CD89)
            : ColorManager.successColor;
    return PressScale(
      onTap: data.onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDesign.space16),
        decoration: AppDesign.cardDecoration(context),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: AppDesign.brandGradient(),
                borderRadius: BorderRadius.circular(AppDesign.radiusMd),
              ),
              child: Icon(data.icon, color: ColorManager.onPrimary, size: 26),
            ),
            const SizedBox(width: AppDesign.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppDesign.strongText(context),
                    ),
                  ),
                  const SizedBox(height: AppDesign.space4),
                  Text(
                    data.description,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: AppDesign.mutedText(context),
                    ),
                  ),
                  const SizedBox(height: AppDesign.space8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (data.highlight ? successColor : accent)
                          .withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(AppDesign.radiusPill),
                    ),
                    child: Text(
                      data.stat,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: data.highlight ? successColor : accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
