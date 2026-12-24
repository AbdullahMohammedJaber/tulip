import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/order_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:flutter/material.dart';

/// Semantic tone for an order status. Colors are tuned per theme so the
/// label keeps >= 4.5:1 against its tinted background in light and dark.
enum _StatusTone { success, info, progress, warning, danger, neutral }

_StatusTone _toneFor(OrderStatus status) {
  switch (status) {
    case OrderStatus.delivered:
    case OrderStatus.completed:
      return _StatusTone.success;
    case OrderStatus.confirmed:
    case OrderStatus.shipped:
      return _StatusTone.info;
    case OrderStatus.processing:
    case OrderStatus.ready:
      return _StatusTone.progress;
    case OrderStatus.pending:
      return _StatusTone.warning;
    case OrderStatus.cancelled:
      return _StatusTone.danger;
    case OrderStatus.refunded:
      return _StatusTone.neutral;
  }
}

/// Foreground color for [status] in the current theme.
Color orderStatusColor(BuildContext context, OrderStatus status) {
  final dark = AppDesign.isDark(context);
  switch (_toneFor(status)) {
    case _StatusTone.success:
      return dark ? const Color(0xff47CD89) : const Color(0xff067647);
    case _StatusTone.info:
      return dark ? const Color(0xff84ADFF) : const Color(0xff1849A9);
    case _StatusTone.progress:
      return dark ? const Color(0xffBDB4FE) : const Color(0xff5925DC);
    case _StatusTone.warning:
      return dark ? const Color(0xffFDB022) : const Color(0xff93370D);
    case _StatusTone.danger:
      return dark ? const Color(0xffF97066) : const Color(0xffB42318);
    case _StatusTone.neutral:
      return AppDesign.mutedText(context);
  }
}

/// Tinted background for [status] in the current theme.
Color orderStatusBackground(BuildContext context, OrderStatus status) {
  return orderStatusColor(
    context,
    status,
  ).withValues(alpha: AppDesign.isDark(context) ? .16 : .10);
}

class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;
  final String statusKey;

  const OrderStatusBadge({
    super.key,
    required this.status,
    required this.statusKey,
  });

  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: orderStatusBackground(context, status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        context.tr(statusKey),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          height: 1.2,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
