import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/checkout_cubit.dart';
import 'package:tulip/controller/checkout_state.dart';
import 'package:tulip/controller/orders_cubit.dart';
import 'package:tulip/controller/profile_cubit.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/kuwait_phone_field.dart';
import 'package:tulip/core/widgets/sheet_handle.dart';
import 'package:tulip/core/models/address_model.dart';
import 'package:tulip/core/models/payment_model.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/utils/global_function/validation.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartActions extends StatelessWidget {
  const CartActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: BlocBuilder<CheckoutCubit, CheckoutState>(
        builder: (context, state) {
          return ButtonWidget(
            title: state.isCheckingOut ? true : context.tr('checkout'),
            shine: true,
            onTap: () async {
              final checkoutCubit = context.read<CheckoutCubit>();
              final profileCubit = context.read<ProfileCubit>();
              // Non-null result means the order was created successfully;
              // a non-empty string is the gateway's payment URL to open.
              final result = await showModalBottomSheet<String?>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: Colors.transparent,
                builder:
                    (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider.value(value: checkoutCubit),
                        BlocProvider.value(value: profileCubit),
                      ],
                      child: const _CheckoutSheet(),
                    ),
              );
              if (result == null || !context.mounted) return;
              final cartCubit = context.read<CartCubit>();
              final cartState = cartCubit.state;
              context.read<OrdersCubit>().createOrder(
                items: cartState.items,
                subtotal: cartState.subtotal,
                shipping: cartState.shipping,
                discount: cartState.discount,
              );
              cartCubit.clearCart(silent: true);
              ToWithFade(AppRoutes.orders);
              if (result.isNotEmpty) {
                ToWithFade(AppRoutes.paymentWebView, arguments: result);
              }
            },
          );
        },
      ),
    );
  }
}

class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet();

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _contactFormKey = GlobalKey<FormState>();
  final _addressFieldKey = GlobalKey<FormFieldState<int>>();
  final _nameController = TextEditingController();
  final _addressPhoneController = TextEditingController();
  final _blockController = TextEditingController();
  final _streetController = TextEditingController();
  final _avenueController = TextEditingController();
  final _buildingController = TextEditingController();
  final _floorController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _extraDirectionsController = TextEditingController();
  final _googleMapController = TextEditingController();
  final _notesController = TextEditingController();

  int? _selectedAddressId;
  int? _selectedDeliveryAreaId;
  bool _showAddressForm = false;
  bool _isDefault = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text =
        context.read<ProfileCubit>().state.user?.phone ?? '';
    context.read<CheckoutCubit>().loadAddresses();
    context.read<CheckoutCubit>().loadDeliveryAreas();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _addressPhoneController.dispose();
    _blockController.dispose();
    _streetController.dispose();
    _avenueController.dispose();
    _buildingController.dispose();
    _floorController.dispose();
    _apartmentController.dispose();
    _extraDirectionsController.dispose();
    _googleMapController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedPadding(
      duration: const Duration(milliseconds: 160),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.86,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: AppDesign.surface(context),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppDesign.radiusXl),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                const SheetHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr('checkout'),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppDesign.strongText(context),
                          ),
                        ),
                      ),
                      _CloseButton(onTap: () => Navigator.pop(context, null)),
                    ],
                  ),
                ),
                Divider(height: 1, color: AppDesign.borderColor(context)),
                Expanded(
                  child: BlocBuilder<CheckoutCubit, CheckoutState>(
                    builder: (context, state) {
                      _syncSelectedAddress(state.addresses);
                      if (state.isLoadingAddresses && state.addresses.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return SingleChildScrollView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        child: Form(
                          key: _contactFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionTitle(
                                icon: Icons.location_on_rounded,
                                text: context.tr('delivery_address'),
                              ),
                              const SizedBox(height: 12),
                              if (state.addresses.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    context.tr('no_addresses'),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppDesign.mutedText(context),
                                    ),
                                  ),
                                )
                              else
                                FormField<int>(
                                  key: _addressFieldKey,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  validator:
                                      (_) =>
                                          _selectedAddressId == null
                                              ? context.tr('select_address')
                                              : null,
                                  builder: (field) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ...state.addresses.map(_addressTile),
                                        if (field.hasError)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 4,
                                              bottom: 10,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.error_outline_rounded,
                                                  size: 14,
                                                  color:
                                                      theme.colorScheme.error,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  field.errorText!,
                                                  style: TextStyle(
                                                    color:
                                                        theme.colorScheme.error,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              _AddAddressToggle(
                                expanded: _showAddressForm,
                                onTap:
                                    () => setState(
                                      () =>
                                          _showAddressForm = !_showAddressForm,
                                    ),
                              ),
                              AnimatedSize(
                                duration: AppDesign.motion(
                                  context,
                                  AppDesign.normal,
                                ),
                                curve: AppDesign.curve,
                                child:
                                    _showAddressForm
                                        ? _addressForm(state)
                                        : const SizedBox.shrink(),
                              ),
                              const SizedBox(height: 24),
                              _SectionTitle(
                                icon: Icons.call_rounded,
                                text: context.tr('phone_number'),
                              ),
                              const SizedBox(height: 10),
                              KuwaitPhoneField(
                                controller: _phoneController,
                                label: context.tr('phone_number'),
                                hint: context.tr('phone_hint'),
                                decoration: _inputDecoration(
                                  context,
                                  context.tr('phone_hint'),
                                ),
                              ),
                              const SizedBox(height: 24),
                              _SectionTitle(
                                icon: Icons.sticky_note_2_rounded,
                                text: context.tr('order_notes'),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _notesController,
                                maxLines: 3,
                                decoration: _inputDecoration(
                                  context,
                                  context.tr('order_notes_hint'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Divider(height: 1, color: AppDesign.borderColor(context)),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, null),
                            child: Text(context.tr('cancel')),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: BlocBuilder<CheckoutCubit, CheckoutState>(
                            builder: (context, state) {
                              return ButtonWidget(
                                title:
                                    state.isCheckingOut
                                        ? true
                                        : context.tr('confirm'),
                                onTap:
                                    state.isCheckingOut
                                        ? null
                                        : () => _submit(context),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final isValid = _contactFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final checkoutCubit = context.read<CheckoutCubit>();

    final orderId = await _runWithLoadingDialog<int?>(
      context,
      message: context.tr('processing_order'),
      action:
          () => checkoutCubit.checkout(
            addressId: _selectedAddressId!,
            customerName: AppStorage.fullName ?? '',
            customerPhone: _phoneController.text,
            couponCode: context.read<CartCubit>().state.appliedCouponCode ?? '',
            notes: _notesController.text.trim(),
          ),
    );
    if (!mounted || !context.mounted) return;
    if (orderId == null) {
      showMessage(
        context.tr(checkoutCubit.state.errorMessage ?? 'checkout_failed'),
        value: false,
      );
      return;
    }

    final payment = await _runWithLoadingDialog<PaymentInitResult?>(
      context,
      message: context.tr('processing_payment'),
      action: () => checkoutCubit.createPayment(orderId: orderId),
    );
    if (!mounted || !context.mounted) return;
    if (payment == null) {
      showMessage(
        context.tr(checkoutCubit.state.errorMessage ?? 'payment_failed'),
        value: false,
      );
    }
    if (!mounted || !context.mounted) return;
    Navigator.pop(context, payment?.paymentUrl ?? '');
  }

  /// Shows a blocking, non-dismissible loading dialog while [action] runs so
  /// the checkout/payment requests always give the user visible feedback,
  /// then closes it regardless of the outcome.
  Future<T> _runWithLoadingDialog<T>(
    BuildContext context, {
    required String message,
    required Future<T> Function() action,
  }) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LoadingDialog(message: message),
    );
    final result = await action();
    if (mounted && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    return result;
  }

  Widget _addressTile(AddressModel address) {
    final selected = _selectedAddressId == address.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDesign.radiusLg),
          onTap: () {
            setState(() => _selectedAddressId = address.id);
            _addressFieldKey.currentState?.didChange(address.id);
          },
          child: AnimatedContainer(
            duration: AppDesign.motion(context, AppDesign.normal),
            curve: AppDesign.curve,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color:
                  selected
                      ? AppDesign.softSurface(context)
                      : AppDesign.surface(context),
              borderRadius: BorderRadius.circular(AppDesign.radiusLg),
              border: Border.all(
                color:
                    selected
                        ? ColorManager.primaryColor
                        : AppDesign.borderColor(context),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppDesign.surfaceMuted(context),
                    borderRadius: BorderRadius.circular(AppDesign.radiusMd),
                  ),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: AppDesign.strongText(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              address.name.isEmpty
                                  ? context.tr('address')
                                  : address.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppDesign.strongText(context),
                              ),
                            ),
                          ),
                          if (address.isDefault) ...[
                            const SizedBox(width: 8),
                            Text(
                              context.tr('default_address'),
                              style: TextStyle(
                                color: AppDesign.mutedText(context),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        address.addressSummary(context.locale.languageCode),
                        style: TextStyle(
                          color: AppDesign.mutedText(context),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: AppDesign.motion(context, AppDesign.fast),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        selected
                            ? ColorManager.primaryStrong
                            : Colors.transparent,
                    border: Border.all(
                      color:
                          selected
                              ? ColorManager.primaryColor
                              : AppDesign.mutedText(context),
                      width: 1.6,
                    ),
                  ),
                  child:
                      selected
                          ? Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: ColorManager.onPrimary,
                          )
                          : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _addressForm(CheckoutState state) {
    final hasDefaultAddress = state.hasDefaultAddress;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
        decoration: BoxDecoration(
          color: AppDesign.surfaceMuted(context),
          borderRadius: BorderRadius.circular(AppDesign.radiusLg),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(_nameController, 'address_title', required: true),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: KuwaitPhoneField(
                  controller: _addressPhoneController,
                  label: context.tr('address_phone'),
                  hint: context.tr('phone_hint'),
                  decoration: _inputDecoration(
                    context,
                    context.tr('address_phone'),
                  ),
                ),
              ),
              _deliveryAreaField(state),
              _field(_blockController, 'block', required: true),
              _field(_streetController, 'street', required: true),
              _field(_avenueController, 'avenue'),
              _field(_buildingController, 'building', required: true),
              _field(_floorController, 'floor'),
              _field(_apartmentController, 'apartment'),
              _field(
                _extraDirectionsController,
                'extra_directions',
                maxLines: 2,
              ),
              _field(_googleMapController, 'google_map_location'),
              if (!hasDefaultAddress)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isDefault,
                  onChanged:
                      (value) => setState(() => _isDefault = value ?? false),
                  title: Text(context.tr('default_address')),
                  activeColor: ColorManager.primaryColor,
                ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(120, 48),
                  ),
                  onPressed:
                      state.isAddingAddress
                          ? null
                          : () async {
                            if (!_formKey.currentState!.validate()) return;
                            final added = await context
                                .read<CheckoutCubit>()
                                .addAddress(_addressData(hasDefaultAddress));
                            if (added && mounted) {
                              _clearAddressForm();
                              setState(() => _showAddressForm = false);
                            }
                          },
                  icon:
                      state.isAddingAddress
                          ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ColorManager.onPrimary,
                            ),
                          )
                          : const Icon(Icons.check_rounded),
                  label: Text(context.tr('save')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _deliveryAreaField(CheckoutState state) {
    final areas = state.deliveryAreas;
    final hasSelection = areas.any(
      (area) => area.id == _selectedDeliveryAreaId,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<int>(
        value: hasSelection ? _selectedDeliveryAreaId : null,
        decoration: _inputDecoration(context, context.tr('delivery_area')),
        hint: state.isLoadingDeliveryAreas ? Text(context.tr('loading')) : null,
        items:
            areas
                .map(
                  (area) => DropdownMenuItem(
                    value: area.id,
                    child: Text(
                      area.localizedName(context.locale.languageCode),
                    ),
                  ),
                )
                .toList(),
        onChanged: (value) => setState(() => _selectedDeliveryAreaId = value),
        validator:
            (value) =>
                value == null ? context.tr('select_delivery_area') : null,
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String key, {
    bool required = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: _inputDecoration(context, context.tr(key)),
        validator: (value) {
          if (!required || (value?.trim().isNotEmpty ?? false)) return null;
          return context.tr('required_field');
        },
      ),
    );
  }

  Map<String, dynamic> _addressData(bool hasDefaultAddress) {
    return {
      'name': _nameController.text.trim(),
      'phone': formatKuwaitPhoneNumber(_addressPhoneController.text),
      'delivery_Area_Id': _selectedDeliveryAreaId,
      'block': _blockController.text.trim(),
      'street': _streetController.text.trim(),
      'avenue': _avenueController.text.trim(),
      'building': _buildingController.text.trim(),
      'floor': _floorController.text.trim(),
      'apartment': _apartmentController.text.trim(),
      'additional_Directions': _extraDirectionsController.text.trim(),
      'google_Map_Location': _googleMapController.text.trim(),
      'is_Default': hasDefaultAddress ? false : _isDefault,
    };
  }

  void _clearAddressForm() {
    _nameController.clear();
    _addressPhoneController.clear();
    _blockController.clear();
    _streetController.clear();
    _avenueController.clear();
    _buildingController.clear();
    _floorController.clear();
    _apartmentController.clear();
    _extraDirectionsController.clear();
    _googleMapController.clear();
    _selectedDeliveryAreaId = null;
    _isDefault = false;
  }

  void _syncSelectedAddress(List<AddressModel> addresses) {
    if (_selectedAddressId != null || addresses.isEmpty || !mounted) {
      return;
    }
    final defaultAddress = addresses.where((address) => address.isDefault);
    _selectedAddressId =
        defaultAddress.isNotEmpty
            ? defaultAddress.first.id
            : addresses.first.id;
  }
}

class _CloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      onPressed: onTap,
      icon: Icon(
        Icons.close_rounded,
        size: 22,
        color: AppDesign.strongText(context),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final IconData? icon;

  const _SectionTitle({required this.text, this.icon});

  @override
  Widget build(BuildContext context) {
    final strong = AppDesign.strongText(context);
    final label = Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 15,
        color: strong,
      ),
    );
    if (icon == null) return Semantics(header: true, child: label);
    return Semantics(
      header: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppDesign.mutedText(context)),
          const SizedBox(width: 8),
          label,
        ],
      ),
    );
  }
}

class _AddAddressToggle extends StatelessWidget {
  final bool expanded;
  final VoidCallback onTap;

  const _AddAddressToggle({required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = AppDesign.accentText(context);
    final duration = AppDesign.motion(context, AppDesign.normal);

    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Semantics(
        button: true,
        expanded: expanded,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDesign.radiusMd),
          onTap: onTap,
          child: _DottedBorderContainer(
            expanded: expanded,
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedRotation(
                    turns: expanded ? 0.125 : 0,
                    duration: duration,
                    child: Icon(Icons.add_rounded, size: 20, color: accent),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('add_new_address'),
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashed border that marks "add new address" as an inline action, distinct
/// from the selectable address cards above it.
class _DottedBorderContainer extends StatelessWidget {
  final bool expanded;
  final Widget child;

  const _DottedBorderContainer({required this.expanded, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color:
            expanded
                ? AppDesign.accentText(context)
                : AppDesign.mutedText(context).withValues(alpha: .6),
        radius: AppDesign.radiusMd,
      ),
      child: child,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4;

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _LoadingDialog extends StatelessWidget {
  final String message;

  const _LoadingDialog({required this.message});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  strokeCap: StrokeCap.round,
                  color: ColorManager.primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppDesign.strongText(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration(
  BuildContext context,
  String label, {
  AppIconName? prefixIcon,
}) {
  return AppDesign.inputDecoration(
    context,
    labelText: label,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    prefixIcon:
        prefixIcon == null
            ? null
            : AppIcon(
              prefixIcon,
              size: 20,
              color: AppDesign.mutedText(context),
            ),
  );
}
