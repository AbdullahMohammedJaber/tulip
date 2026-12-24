import 'package:tulip/controller/orders_cubit.dart';
import 'package:tulip/controller/orders_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/order_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/screen/tools/tools_components.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Personal spending summary computed from the shopper's order history:
/// totals, savings, a six-month chart and an order status breakdown.
class SpendingInsightsScreen extends StatefulWidget {
  const SpendingInsightsScreen({super.key});

  @override
  State<SpendingInsightsScreen> createState() => _SpendingInsightsScreenState();
}

class _SpendingInsightsScreenState extends State<SpendingInsightsScreen> {
  static const int _maxPages = 10;

  @override
  void initState() {
    super.initState();
    _loadAllOrders();
  }

  Future<void> _loadAllOrders() async {
    final cubit = context.read<OrdersCubit>();
    await cubit.loadMyOrders();
    var pages = 1;
    while (mounted && cubit.state.hasNextPage && pages < _maxPages) {
      await cubit.loadNextPage();
      pages++;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ToolsScaffold(
      title: context.tr('spending_insights'),
      subtitle: context.tr('spending_insights_description'),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state.status == OrdersStatus.failure) {
            return ErrorRetryState(
              center: true,
              message: context.tr(state.errorMessage ?? 'unable_to_load'),
              onRetry: _loadAllOrders,
            );
          }
          if (state.status == OrdersStatus.loading ||
              state.status == OrdersStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.orders.isEmpty) {
            return ToolEmptyState(
              icon: Icons.insights_rounded,
              title: context.tr('insights_empty_title'),
              message: context.tr('insights_empty_message'),
            );
          }
          return _InsightsBody(
            insights: _SpendingInsights.from(state.orders),
            loadingMore: state.loadingMore,
          );
        },
      ),
    );
  }
}

class _SpendingInsights {
  final int orderCount;
  final int itemCount;
  final double totalSpent;
  final double totalSaved;
  final double thisMonth;
  final double lastMonth;
  final List<MapEntry<DateTime, double>> months;
  final Map<String, int> statusCounts;

  const _SpendingInsights({
    required this.orderCount,
    required this.itemCount,
    required this.totalSpent,
    required this.totalSaved,
    required this.thisMonth,
    required this.lastMonth,
    required this.months,
    required this.statusCounts,
  });

  double get averageOrder => orderCount == 0 ? 0 : totalSpent / orderCount;

  static bool _counts(OrderModel order) =>
      order.status != OrderStatus.cancelled &&
      order.status != OrderStatus.refunded;

  factory _SpendingInsights.from(List<OrderModel> orders) {
    final now = DateTime.now();
    final monthStarts = [
      for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    final monthTotals = {for (final month in monthStarts) month: 0.0};
    final statusCounts = <String, int>{};

    var spent = 0.0;
    var saved = 0.0;
    var items = 0;
    var counted = 0;
    for (final order in orders) {
      statusCounts[order.statusKey] = (statusCounts[order.statusKey] ?? 0) + 1;
      if (!_counts(order)) continue;
      counted++;
      spent += order.total;
      saved += order.discount;
      items += order.itemsCount;
      final month = DateTime(order.createdAt.year, order.createdAt.month);
      if (monthTotals.containsKey(month)) {
        monthTotals[month] = monthTotals[month]! + order.total;
      }
    }

    return _SpendingInsights(
      orderCount: counted,
      itemCount: items,
      totalSpent: spent,
      totalSaved: saved,
      thisMonth: monthTotals[monthStarts.last] ?? 0,
      lastMonth: monthTotals[monthStarts[4]] ?? 0,
      months: monthTotals.entries.toList(),
      statusCounts: statusCounts,
    );
  }
}

class _InsightsBody extends StatelessWidget {
  final _SpendingInsights insights;
  final bool loadingMore;

  const _InsightsBody({required this.insights, required this.loadingMore});

  @override
  Widget build(BuildContext context) {
    final change =
        insights.lastMonth <= 0
            ? null
            : ((insights.thisMonth - insights.lastMonth) / insights.lastMonth) *
                100;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (loadingMore)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(minHeight: 3),
          ),
        Reveal(
          child: _HeroCard(
            thisMonth: insights.thisMonth,
            changePercent: change,
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          index: 1,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              _StatTile(
                icon: Icons.account_balance_wallet_outlined,
                label: context.tr('total_spent'),
                value: priceLabel(insights.totalSpent),
              ),
              _StatTile(
                icon: Icons.savings_outlined,
                label: context.tr('total_saved'),
                value: priceLabel(insights.totalSaved),
              ),
              _StatTile(
                icon: Icons.receipt_long_outlined,
                label: context.tr('orders'),
                value: '${insights.orderCount}',
              ),
              _StatTile(
                icon: Icons.shopping_basket_outlined,
                label: context.tr('average_order'),
                value: priceLabel(insights.averageOrder),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Reveal(index: 2, child: _MonthlyChart(months: insights.months)),
        const SizedBox(height: 16),
        Reveal(
          index: 3,
          child: _StatusBreakdown(counts: insights.statusCounts),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final double thisMonth;
  final double? changePercent;

  const _HeroCard({required this.thisMonth, required this.changePercent});

  @override
  Widget build(BuildContext context) {
    final onBrand = ColorManager.onPrimary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppDesign.brandGradient(),
        borderRadius: BorderRadius.circular(AppDesign.radiusLg),
        boxShadow: AppDesign.brandShadow(alpha: .3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('spent_this_month'),
            style: TextStyle(
              color: onBrand.withValues(alpha: .9),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            priceLabel(thisMonth),
            style: TextStyle(
              color: onBrand,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (changePercent != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  changePercent! > 0
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: onBrand,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  context.tr(
                    'vs_last_month',
                    args: ['${changePercent!.abs().round()}%'],
                  ),
                  style: TextStyle(
                    color: onBrand,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppDesign.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: AppDesign.accentText(context), size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppDesign.strongText(context),
                  ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppDesign.mutedText(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  final List<MapEntry<DateTime, double>> months;

  const _MonthlyChart({required this.months});

  @override
  Widget build(BuildContext context) {
    final maxValue = months.fold<double>(
      0,
      (max, entry) => entry.value > max ? entry.value : max,
    );
    final locale = context.locale.languageCode;
    const chartHeight = 140.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDesign.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('last_six_months'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppDesign.strongText(context),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: chartHeight + 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final entry in months)
                  Expanded(
                    child: Tooltip(
                      message: priceLabel(entry.value),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          AnimatedContainer(
                            duration: AppDesign.motion(context, AppDesign.slow),
                            curve: AppDesign.curve,
                            height:
                                maxValue <= 0
                                    ? 4
                                    : (entry.value / maxValue * chartHeight)
                                        .clamp(4.0, chartHeight),
                            margin: const EdgeInsets.symmetric(horizontal: 7),
                            decoration: BoxDecoration(
                              gradient:
                                  entry.value > 0
                                      ? AppDesign.brandGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      )
                                      : null,
                              color:
                                  entry.value > 0
                                      ? null
                                      : AppDesign.borderColor(context),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            DateFormat.MMM(locale).format(entry.key),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppDesign.mutedText(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBreakdown extends StatelessWidget {
  final Map<String, int> counts;

  const _StatusBreakdown({required this.counts});

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (sum, value) => sum + value);
    final entries =
        counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDesign.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('orders_by_status'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppDesign.strongText(context),
            ),
          ),
          const SizedBox(height: 12),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr(entry.key),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppDesign.strongText(context),
                          ),
                        ),
                      ),
                      Text(
                        '${entry.value}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppDesign.accentText(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : entry.value / total,
                      minHeight: 6,
                      backgroundColor: AppDesign.surfaceMuted(context),
                      color: AppDesign.accentText(context),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
