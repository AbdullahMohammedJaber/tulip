import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/utils/global_function/validation.dart';
import 'package:tulip/utils/services/string.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class KuwaitPhoneField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool showLabelAbove;
  final InputDecoration? decoration;
  final TextStyle? style;
  final TextInputAction? textInputAction;

  const KuwaitPhoneField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.showLabelAbove = false,
    this.decoration,
    this.style,
    this.textInputAction,
  });

  @override
  State<KuwaitPhoneField> createState() => _KuwaitPhoneFieldState();
}

class _KuwaitPhoneFieldState extends State<KuwaitPhoneField> {
  @override
  void initState() {
    super.initState();
    _syncLocalNumber();
  }

  @override
  void didUpdateWidget(covariant KuwaitPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _syncLocalNumber();
    }
  }

  void _syncLocalNumber() {
    final localNumber = kuwaitLocalPhoneNumber(widget.controller.text);
    if (widget.controller.text == localNumber) return;
    widget.controller.value = TextEditingValue(
      text: localNumber,
      selection: TextSelection.collapsed(offset: localNumber.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.phone,
      textInputAction: widget.textInputAction,
      cursorColor: ColorManager.primaryColor,
      style: widget.style,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(8),
      ],
      decoration: _decoration(context),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return StringApp.requiredField;
        }
        if (!isKuwaitPhoneNumberValid(value)) {
          return StringApp.phoneFalse;
        }
        return null;
      },
    );

    if (!widget.showLabelAbove) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
          child: Text(
            widget.label,
            style: TextStyle(
              color: AppDesign.strongText(context),
              fontSize: 13,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        field,
      ],
    );
  }

  InputDecoration _decoration(BuildContext context) {
    final base =
        widget.decoration ??
        AppDesign.inputDecoration(
          context,
          labelText: widget.showLabelAbove ? null : widget.label,
          hintText: widget.hint,
        );

    return base.copyWith(
      hintText: widget.hint ?? base.hintText,
      prefixIcon: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: AppIcon(
            AppIconName.phone,
            size: 20,
            color: AppDesign.mutedText(context),
          ),
        ),
      ),
      prefixIconConstraints: const BoxConstraints.tightFor(
        width: 48,
        height: 48,
      ),
      prefixText: '+965 ',
      prefixStyle: TextStyle(
        color: AppDesign.strongText(context),
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
