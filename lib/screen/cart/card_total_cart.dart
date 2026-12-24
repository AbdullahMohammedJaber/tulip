import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/widgets/glass_container.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/screen/cart/cart_action.dart';
import 'package:tulip/screen/cart/copon_field.dart';
import 'package:tulip/screen/cart/price_row.dart';
import 'package:tulip/utils/global_function/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Order summary: coupon, price breakdown, checkout.
class CartTotalCard extends StatelessWidget {
  const CartTotalCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final currency = AppStorage.currency;
        return GlassContainer(
          padding: const EdgeInsets.all(AppDesign.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('cart_total'),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppDesign.strongText(context),
                ),
              ),
              const SizedBox(height: AppDesign.space16),
              const CouponField(),
              const SizedBox(height: AppDesign.space16),
              PriceRow(
                title: context.tr('subtotal'),
                value: "${state.subtotal.toStringAsFixed(2)} $currency",
              ),
              if (state.discount > 0)
                PriceRow(
                  title: context.tr('coupon_discount'),
                  value: "-${state.discount.toStringAsFixed(2)} $currency",
                  isDiscount: true,
                ),
              PriceRow(
                title: context.tr('shipping'),
                value: "${state.shipping.toStringAsFixed(2)} $currency",
              ),
              if (AppStorage.taxEnabled)
                PriceRow(
                  title: context.tr(
                    'tax',
                    namedArgs: {
                      'percentage': formatPrice(AppStorage.taxPercentage),
                    },
                  ),
                  value: "${state.tax.toStringAsFixed(2)} $currency",
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Divider(color: AppDesign.borderColor(context)),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('total'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppDesign.strongText(context),
                      ),
                    ),
                  ),
                  AnimatedNumber(
                    value: state.total,
                    format: (value) => '${value.toStringAsFixed(2)} $currency',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppDesign.accentText(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDesign.space16),
              const CartActions(),
            ],
          ),
        );
      },
    );
  }
}
