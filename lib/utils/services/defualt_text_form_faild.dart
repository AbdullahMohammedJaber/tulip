// ignore_for_file: must_be_immutable, avoid_init_to_null, unnecessary_null_in_if_null_operators, prefer_const_constructors

import 'package:easy_localization/easy_localization.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:tulip/utils/theme/font_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/svg.dart';

import 'flip_view.dart';

class TextFormFieldWidget extends StatefulWidget {
  final TextInputType? textInputType;
  final String? hintText;
  final TextEditingController? controller;
  final Function()? onTap;
  final Function(String)? onTapDoneKey;
  final Function(dynamic)? onChange;

  final bool? isIcon;
  final String? pathIcon;
  final String? pathIconPrefix;

  final bool? isRequired;
  final TextInputAction? textInputAction;
  bool? obscureText;
  final Function? ontapIcon;
  final Function? ontapIconPrefix;

  final bool? isPassword;
  final bool? isEmail;
  final EdgeInsets? edgeInsets;
  final dynamic maxLine;
  final Color? colorIconsPaht;
  String? initValue;
  final bool? isPreffix;
  final Widget? customIcon;
  bool isDouble;

  /// Optional visible label rendered above the field.
  final String? label;
  TextFormFieldWidget({
    super.key,
    this.label,
    this.textInputType,
    this.isDouble = false,
    this.customIcon,
    this.ontapIconPrefix,
    this.pathIconPrefix,
    this.hintText,
    this.colorIconsPaht,
    this.ontapIcon,
    this.controller,
    this.onChange,
    this.initValue = null,
    this.isEmail = false,
    this.maxLine = 1,
    this.isPassword = false,
    this.obscureText = false,
    this.onTap,
    this.textInputAction = TextInputAction.next,
    this.isRequired = false,
    this.isIcon = false,
    this.onTapDoneKey,
    this.pathIcon,
    this.isPreffix = false,
    this.edgeInsets = const EdgeInsets.all(20),
  });

  @override
  State<TextFormFieldWidget> createState() => _TextFormFieldWidgetState();
}

class _TextFormFieldWidgetState extends State<TextFormFieldWidget> {
  var emailRegExp =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      obscureText: widget.obscureText!,
      controller: widget.controller,
      maxLines: widget.maxLine,
      textInputAction: widget.textInputAction,
      keyboardType: widget.textInputType ?? TextInputType.none,
      onTap: widget.onTap,
      onFieldSubmitted: widget.onTapDoneKey,
      cursorColor: ColorManager.primaryColor,
      autofillHints:
          widget.isEmail!
              ? const [AutofillHints.email]
              : widget.isPassword!
              ? const [AutofillHints.password]
              : null,
      inputFormatters:
          widget.isDouble
              ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,}$'))]
              : null,
      initialValue: widget.initValue,
      scrollPadding: widget.edgeInsets!,
      validator: (value) {
        if (widget.isRequired!) {
          if (widget.isPassword!) {
            if (value!.length < 6) {
              return "Password less 6 characters".tr();
            } else {
              return null;
            }
          } else if (widget.isEmail!) {
            RegExp regExp = RegExp(emailRegExp);
            if (!regExp.hasMatch(value!)) {
              return "You Must Enter A Valid Email".tr();
            } else {
              return null;
            }
          }
          if (value!.isEmpty) {
            return "Please fill in this field".tr();
          } else {
            return null;
          }
        } else {
          return null;
        }
      },
      onChanged: widget.onChange ?? null,
      style: TextStyle(
        fontFamily: FontConstants.fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppDesign.strongText(context),
      ),
      decoration: AppDesign.inputDecoration(
        context,
        hintText: widget.hintText,
        suffixIcon:
            widget.isIcon!
                ? _FieldIconButton(
                  onTap: () => widget.ontapIcon?.call(),
                  child:
                      _isSvg(widget.pathIcon)
                          ? FlipView(
                            // The eye SVG has no inner padding, so at the
                            // prefix icons' size it reads much heavier.
                            child: SvgPicture.asset(
                              widget.pathIcon!,
                              width: 15,
                              height: 15,
                              colorFilter: ColorFilter.mode(
                                AppDesign.mutedText(context),
                                BlendMode.srcIn,
                              ),
                            ),
                          )
                          : Image.asset(
                            widget.pathIcon!,
                            height: 22,
                            width: 22,
                          ),
                )
                : widget.customIcon,
        prefixIcon:
            widget.isPreffix!
                ? _FieldIconButton(
                  onTap: () => widget.ontapIconPrefix?.call(),
                  child:
                      _isSvg(widget.pathIconPrefix)
                          ? SvgPicture.asset(
                            widget.pathIconPrefix!,
                            width: 20,
                            height: 20,
                            colorFilter: ColorFilter.mode(
                              AppDesign.mutedText(context),
                              BlendMode.srcIn,
                            ),
                          )
                          : Image.asset(
                            widget.pathIconPrefix!,
                            height: 22,
                            width: 22,
                          ),
                )
                : null,
      ),
    );

    final label = widget.label;
    if (label == null || label.isEmpty) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: FontConstants.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppDesign.strongText(context),
            ),
          ),
        ),
        field,
      ],
    );
  }

  bool _isSvg(String? path) => path?.toLowerCase().endsWith('.svg') ?? false;
}

/// 48x48 hit area for icons inside a text field.
class _FieldIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _FieldIconButton({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 22,
      child: SizedBox(width: 48, height: 48, child: Center(child: child)),
    );
  }
}
