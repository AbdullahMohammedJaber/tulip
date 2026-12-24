import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/mock_data/test_mode_data.dart';
import 'package:tulip/core/models/cart_item_model.dart';
import 'package:tulip/core/models/order_model.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/app_title_bar.dart';
import 'package:tulip/core/widgets/entrance_fade.dart';
import 'package:tulip/core/widgets/sheet_handle.dart';
import 'package:tulip/controller/orders_cubit.dart';
import 'package:tulip/controller/orders_state.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/screen/widget/order_status_badge.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:tulip/utils/theme/font_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadMyOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTitleBar(title: context.tr('orders')),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state.status == OrdersStatus.loading && state.orders.isEmpty) {
            return const ListTileShimmer();
          }
          if (state.status == OrdersStatus.failure && state.orders.isEmpty) {
            return ErrorRetryState(
              center: true,
              message: context.tr(
                state.errorMessage ?? 'unable_to_load_orders',
              ),
              onRetry: () => context.read<OrdersCubit>().loadMyOrders(),
            );
          }
          if (state.orders.isEmpty) {
            return const _OrdersEmptyState();
          }

          final filtered =
              _selectedStatus == null
                  ? state.orders
                  : state.orders
                      .where((order) => order.status == _selectedStatus)
                      .toList();

          final headerCount =
              _selectedStatus == null
                  ? (state.totalCount > 0
                      ? state.totalCount
                      : state.orders.length)
                  : filtered.length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    context
                        .tr('orders_count')
                        .replaceFirst('{count}', '$headerCount'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppDesign.mutedText(context),
                    ),
                  ),
                ),
              ),
              _StatusFilterBar(
                selected: _selectedStatus,
                orders: state.orders,
                onChanged: (status) => setState(() => _selectedStatus = status),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppDesign.motion(context, AppDesign.normal),
                  child:
                      filtered.isEmpty
                          ? const _FilteredEmptyState(
                            key: ValueKey('orders-filter-empty'),
                          )
                          : NotificationListener<ScrollNotification>(
                            key: ValueKey(
                              '${_selectedStatus?.name}-${filtered.length}',
                            ),
                            onNotification: (notification) {
                              if (_selectedStatus != null) return false;
                              final metrics = notification.metrics;
                              if (metrics.pixels >=
                                  metrics.maxScrollExtent - 120) {
                                context.read<OrdersCubit>().loadNextPage();
                              }
                              return false;
                            },
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                              itemCount:
                                  filtered.length +
                                  (state.loadingMore && _selectedStatus == null
                                      ? 1
                                      : 0),
                              separatorBuilder:
                                  (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                if (index >= filtered.length) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(12),
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                return FadeSlideIn(
                                  index: index,
                                  child: _OrderCard(order: filtered[index]),
                                );
                              },
                            ),
                          ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusTabOption {
  final OrderStatus? status;
  final String labelKey;

  const _StatusTabOption(this.status, this.labelKey);
}

const _statusTabOptions = <_StatusTabOption>[
  _StatusTabOption(null, 'order_status_all'),
  _StatusTabOption(OrderStatus.pending, 'pending'),
  _StatusTabOption(OrderStatus.confirmed, 'confirmed'),
  _StatusTabOption(OrderStatus.processing, 'processing'),
  _StatusTabOption(OrderStatus.ready, 'ready'),
  _StatusTabOption(OrderStatus.shipped, 'shipped'),
  _StatusTabOption(OrderStatus.delivered, 'delivered'),
  _StatusTabOption(OrderStatus.completed, 'completed'),
  _StatusTabOption(OrderStatus.cancelled, 'cancelled'),
  _StatusTabOption(OrderStatus.refunded, 'refunded'),
];

class _StatusFilterBar extends StatelessWidget {
  final OrderStatus? selected;
  final List<OrderModel> orders;
  final ValueChanged<OrderStatus?> onChanged;

  const _StatusFilterBar({
    required this.selected,
    required this.orders,
    required this.onChanged,
  });

  int _countFor(OrderStatus? status) {
    if (status == null) return orders.length;
    return orders.where((order) => order.status == status).length;
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppDesign.motion(context, AppDesign.normal);

    return SizedBox(
      height: AppDesign.minTouchTarget,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _statusTabOptions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = _statusTabOptions[index];
          final isSelected = option.status == selected;
          final count = _countFor(option.status);
          final foreground =
              isSelected
                  ? ColorManager.onPrimary
                  : AppDesign.strongText(context);

          return Semantics(
            button: true,
            selected: isSelected,
            child: Material(
              color:
                  isSelected
                      ? ColorManager.primaryStrong
                      : AppDesign.surface(context),
              shape: StadiumBorder(
                side: BorderSide(
                  color:
                      isSelected
                          ? ColorManager.primaryStrong
                          : AppDesign.borderColor(context),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(option.status),
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppDesign.curve,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr(option.labelKey),
                        style: TextStyle(
                          fontFamily: FontConstants.fontFamily,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: foreground,
                        ),
                      ),
                      if (count > 0) ...[
                        const SizedBox(width: 6),
                        Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: foreground.withValues(alpha: .7),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrdersEmptyState extends StatelessWidget {
  const _OrdersEmptyState();

  @override
  Widget build(BuildContext context) {
    final storeName = AppStorage.appName ?? context.tr('app_name');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/no_order.png',
                width: 200,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 24),
              Text(
                context.tr('orders_empty_title'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppDesign.strongText(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr(
                  'orders_empty_subtitle',
                  namedArgs: {'store': storeName},
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppDesign.mutedText(context),
                ),
              ),
              const SizedBox(height: 28),
              ButtonWidget(
                title: context.tr('order_now'),
                onTap: () => ToRemoveAll(AppRoutes.root),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  const _FilteredEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              AppIconName.order,
              size: 36,
              color: AppDesign.mutedText(context),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('orders_empty_filtered'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppDesign.mutedText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final muted = AppDesign.mutedText(context);

    return Material(
      color: AppDesign.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.radiusLg),
        side: AppDesign.softBorder(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showOrderDetails(context, order),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${order.id}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppDesign.strongText(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatOrderDate(order.createdAt),
                          style: TextStyle(fontSize: 13, color: muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OrderStatusBadge(
                    status: order.status,
                    statusKey: order.statusKey,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: AppDesign.borderColor(context)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('total_price'),
                      style: TextStyle(fontSize: 14, color: muted),
                    ),
                  ),
                  _Money(
                    value: order.total,
                    fontSize: 16,
                    color: AppDesign.strongText(context),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, color: muted, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showOrderDetails(BuildContext context, OrderModel order) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _OrderDetailsSheet(order: order),
  );
}

class _OrderDetailsSheet extends StatefulWidget {
  final OrderModel order;

  const _OrderDetailsSheet({required this.order});

  @override
  State<_OrderDetailsSheet> createState() => _OrderDetailsSheetState();
}

class _OrderDetailsSheetState extends State<_OrderDetailsSheet> {
  late OrderModel _order = widget.order;
  bool _isLoadingDetails = true;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final details = await context.read<OrdersCubit>().fetchOrderDetails(
      widget.order,
    );
    if (!mounted) return;
    setState(() {
      if (details != null) _order = details;
      _isLoadingDetails = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final items = testMode ? TestModeData.orderPreviewItems : order.items;
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);

    return DraggableScrollableSheet(
      initialChildSize: .72,
      minChildSize: .5,
      maxChildSize: .92,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            const SheetHandle(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#${order.id}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: strong,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatOrderDate(order.createdAt),
                              style: TextStyle(fontSize: 14, color: muted),
                            ),
                          ],
                        ),
                      ),
                      OrderStatusBadge(
                        status: order.status,
                        statusKey: order.statusKey,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.tr('products'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: strong,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (items.isNotEmpty)
                    for (final item in items) _OrderProductRow(item: item)
                  else if (_isLoadingDetails)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    Text(
                      context
                          .tr('order_items_count')
                          .replaceFirst('{count}', '${order.itemsCount}'),
                      style: TextStyle(fontSize: 14, color: muted),
                    ),
                  if ((order.deliveryAddress?.trim().isNotEmpty ?? false) ||
                      (order.notes?.trim().isNotEmpty ?? false)) ...[
                    const SizedBox(height: 16),
                    if (order.deliveryAddress?.trim().isNotEmpty ?? false)
                      _InfoBlock(
                        title: context.tr('delivery_address'),
                        content: order.deliveryAddress!,
                      ),
                    if (order.notes?.trim().isNotEmpty ?? false) ...[
                      const SizedBox(height: 12),
                      _InfoBlock(
                        title: context.tr('order_notes'),
                        content: order.notes!,
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                  Divider(color: AppDesign.borderColor(context)),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: context.tr('subtotal'),
                    value: order.subtotal,
                  ),
                  if (order.discount > 0)
                    _SummaryRow(
                      label: context.tr('coupon_discount'),
                      value: -order.discount,
                    ),
                  if (order.tax > 0)
                    _SummaryRow(label: context.tr('tax'), value: order.tax),
                  _SummaryRow(
                    label: context.tr('shipping'),
                    value: order.shipping,
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: context.tr('total_price'),
                    value: order.total,
                    emphasize: true,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String title;
  final String content;

  const _InfoBlock({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppDesign.surfaceMuted(context),
        borderRadius: BorderRadius.circular(AppDesign.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppDesign.strongText(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: TextStyle(
              color: AppDesign.mutedText(context),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderProductRow extends StatelessWidget {
  final CartItemModel item;

  const _OrderProductRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppDesign.surfaceMuted(context),
              borderRadius: BorderRadius.circular(AppDesign.radiusSm),
            ),
            child:
                item.product.hasNetworkImage
                    ? Image.network(
                      item.product.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) => Padding(
                            padding: const EdgeInsets.all(12),
                            child: Image.asset(
                              'assets/images/app_logo.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                    )
                    : Image.asset(item.product.imageAsset, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.localizedName(context.locale.languageCode),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppDesign.strongText(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${context.tr('quantity')}: ${item.quantity}',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppDesign.mutedText(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _Money(
            value: item.totalPrice,
            fontSize: 14,
            color: AppDesign.strongText(context),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool emphasize;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    final strong = AppDesign.strongText(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: emphasize ? 16 : 14,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
              color: emphasize ? strong : AppDesign.mutedText(context),
            ),
          ),
          _Money(
            value: value,
            fontSize: emphasize ? 18 : 14,
            color: value < 0 ? ColorManager.successColor : strong,
            weight: emphasize ? FontWeight.w800 : FontWeight.w600,
          ),
        ],
      ),
    );
  }
}

class _Money extends StatelessWidget {
  final double value;
  final double fontSize;
  final Color color;
  final FontWeight weight;

  const _Money({
    required this.value,
    required this.fontSize,
    required this.color,
    this.weight = FontWeight.w800,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '${value.toStringAsFixed(2)} ${AppStorage.currency}',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: weight,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

String _formatOrderDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
