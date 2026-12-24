import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Coupon input with an outlined "apply" button beside it.
class CouponField extends StatefulWidget {
  const CouponField({super.key});

  @override
  State<CouponField> createState() => _CouponFieldState();
}

class _CouponFieldState extends State<CouponField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
          child: Text(
            context.tr('coupon_discount'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppDesign.strongText(context),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: AppDesign.controlHeight,
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _applyCoupon(context),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppDesign.strongText(context),
                  ),
                  decoration: AppDesign.inputDecoration(
                    context,
                    hintText: context.tr('coupon_hint'),
                    fillColor: AppDesign.surfaceMuted(context),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDesign.space8),
            _button(context),
          ],
        ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final isLoading = state.isApplyingCoupon;
        return SizedBox(
          height: AppDesign.controlHeight,
          child: OutlinedButton(
            onPressed: isLoading ? null : () => _applyCoupon(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(96, AppDesign.controlHeight),
              side: BorderSide(
                color: AppDesign.strongText(context),
                width: 1.2,
              ),
            ),
            child:
                isLoading
                    ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppDesign.strongText(context),
                      ),
                    )
                    : Text(context.tr('apply')),
          ),
        );
      },
    );
  }

  Future<void> _applyCoupon(BuildContext context) async {
    final applied = await context.read<CartCubit>().applyCoupon(
      _controller.text,
    );
    if (applied) {
      _controller.clear();
    }
  }
}
