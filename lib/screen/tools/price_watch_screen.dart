import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/shopping_tools_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/screen/tools/tools_components.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Watched products with the saved price, the live price and the change.
class PriceWatchScreen extends StatefulWidget {
  const PriceWatchScreen({super.key});

  @override
  State<PriceWatchScreen> createState() => _PriceWatchScreenState();
}

class _PriceWatchScreenState extends State<PriceWatchScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ShoppingToolsCubit>().refreshWatches();
  }

  @override
  Widget build(BuildContext context) {
    return ToolsScaffold(
      title: context.tr('price_watch'),
      subtitle: context.tr('price_watch_description'),
      body: BlocBuilder<ShoppingToolsCubit, ShoppingToolsState>(
        builder: (context, state) {
          if (state.priceWatches.isEmpty) {
            return ToolEmptyState(
              icon: Icons.trending_down_rounded,
              title: context.tr('price_watch_empty_title'),
              message: context.tr('price_watch_empty_message'),
            );
          }

          // Drops first, then everything else in the order it was added.
          final watches = [
            ...state.priceWatches.where((watch) => watch.hasDropped),
            ...state.priceWatches.where((watch) => !watch.hasDropped),
          ];
          final totalSaving = state.droppedWatches.fold<double>(
            0,
            (total, watch) => total + watch.difference,
          );

          return RefreshIndicator(
            color: ColorManager.primaryStrong,
            onRefresh:
                () => context.read<ShoppingToolsCubit>().refreshWatches(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (state.isRefreshingWatches)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(minHeight: 3),
                  ),
                if (totalSaving > 0)
                  Reveal(child: _SavingBanner(amount: totalSaving)),
                for (var i = 0; i < watches.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Reveal(
                      index: i + 1,
                      child: _WatchTile(watch: watches[i]),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SavingBanner extends StatelessWidget {
  final double amount;

  const _SavingBanner({required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(AppDesign.space16),
      decoration: BoxDecoration(
        gradient: AppDesign.brandGradient(),
        borderRadius: BorderRadius.circular(AppDesign.radiusLg),
        boxShadow: AppDesign.brandShadow(alpha: .3),
      ),
      child: Row(
        children: [
          Icon(Icons.savings_rounded, color: ColorManager.onPrimary, size: 32),
          const SizedBox(width: AppDesign.space12),
          Expanded(
            child: Text(
              context.tr('price_watch_saving', args: [priceLabel(amount)]),
              style: TextStyle(
                color: ColorManager.onPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchTile extends StatelessWidget {
  final PriceWatchModel watch;

  const _WatchTile({required this.watch});

  @override
  Widget build(BuildContext context) {
    final isDark = AppDesign.isDark(context);
    final success =
        isDark ? const Color(0xff47CD89) : ColorManager.successColor;
    final danger = isDark ? const Color(0xffF97066) : ColorManager.errorColor;
    final muted = AppDesign.mutedText(context);

    final Color changeColor;
    final String changeLabel;
    if (watch.hasDropped) {
      changeColor = success;
      changeLabel = context.tr(
        'price_dropped_by',
        args: ['${watch.dropPercent}'],
      );
    } else if (watch.hasRisen) {
      changeColor = danger;
      changeLabel = context.tr('price_went_up');
    } else {
      changeColor = muted;
      changeLabel = context.tr('price_unchanged');
    }

    return ToolProductRow(
      product: watch.product,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                priceLabel(watch.currentPrice),
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color:
                      watch.hasDropped
                          ? success
                          : AppDesign.accentText(context),
                ),
              ),
              if (watch.hasDropped || watch.hasRisen)
                Text(
                  priceLabel(watch.savedPrice),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: muted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            changeLabel,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: changeColor,
            ),
          ),
        ],
      ),
      trailing: IconButton(
        tooltip: context.tr('stop_watching'),
        icon: Icon(Icons.notifications_off_outlined, color: muted),
        onPressed:
            () => context.read<ShoppingToolsCubit>().removeWatch(
              watch.product.id,
            ),
      ),
    );
  }
}
