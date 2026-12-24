import 'dart:ui' as ui;

import 'package:tulip/controller/auth_cubit.dart';
import 'package:tulip/core/data/request/auth/forgot_password_request.dart';
import 'package:tulip/core/data/request/auth/reset_password_request.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/screen/auth/widget_auth.dart';
import 'package:tulip/utils/global_function/validation.dart';
import 'package:tulip/utils/services/string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController email = TextEditingController();
  final _key = GlobalKey<FormState>();

  @override
  void dispose() {
    email.dispose();
    context.read<AuthCubit>().closeAllLoading();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return authScreenScaffold(
          context: context,
          child: Form(
            key: _key,
            child: authCard(
              context: context,
              title: context.tr('forgot_password'),
              subtitle: context.tr('forgot_password_subtitle'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  formAuth(
                    context,
                    hint: context.tr('auth_email_hint'),
                    title: context.tr('email_address'),
                    controller: email,
                    textInputType: TextInputType.emailAddress,
                    validator: (p0) {
                      if (!isRequiredTextValid(email.text)) {
                        return StringApp.requiredField;
                      } else if (!isEmailValid(email.text)) {
                        return StringApp.emailFalse;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  buttonAuth(
                    loading: state.loading,
                    title: context.tr('confirm'),
                    onTap: () {
                      if (_key.currentState!.validate()) {
                        context.read<AuthCubit>().forgotPassword(
                          ForgotPasswordRequestModel(email: email.text),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ResetPasswordCodeScreen extends StatefulWidget {
  final String email;

  const ResetPasswordCodeScreen({super.key, required this.email});

  @override
  State<ResetPasswordCodeScreen> createState() =>
      _ResetPasswordCodeScreenState();
}

class _ResetPasswordCodeScreenState extends State<ResetPasswordCodeScreen> {
  final TextEditingController otp = TextEditingController();
  final TextEditingController newPassword = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();
  final _key = GlobalKey<FormState>();

  @override
  void dispose() {
    otp.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
    otpFocusNode.dispose();
    context.read<AuthCubit>().closeAllLoading();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pinThemes = appPinThemes(context);

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return authScreenScaffold(
          context: context,
          child: Form(
            key: _key,
            child: authCard(
              context: context,
              title: context.tr('reset_password'),
              subtitle: context.tr(
                'reset_password_code_subtitle',
                namedArgs: {'email': widget.email},
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Directionality(
                    textDirection: ui.TextDirection.ltr,
                    child: Pinput(
                      length: 6,
                      controller: otp,
                      focusNode: otpFocusNode,
                      defaultPinTheme: pinThemes.base,
                      errorPinTheme: pinThemes.error,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      validator: (value) {
                        if (otp.text.isEmpty) {
                          return StringApp.requiredField;
                        } else if (otp.text.length < 6) {
                          return context.tr('pin_incorrect');
                        }
                        return null;
                      },
                      hapticFeedbackType: HapticFeedbackType.lightImpact,
                      onCompleted: (pin) {
                        otp.text = pin;
                        setState(() {});
                      },
                      focusedPinTheme: pinThemes.focused,
                      submittedPinTheme: pinThemes.submitted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  formAuth(
                    context,
                    hint: context.tr('new_password_hint'),
                    title: context.tr('new_password'),
                    controller: newPassword,
                    textInputType: TextInputType.visiblePassword,
                    obscureText: true,
                    validator: (p0) {
                      if (!isRequiredTextValid(newPassword.text)) {
                        return StringApp.requiredField;
                      } else if (newPassword.text.length < 8) {
                        return StringApp.passwordLessDigit;
                      } else if (!isPasswordValid(newPassword.text)) {
                        return StringApp.passwordNotContainChar;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  formAuth(
                    context,
                    hint: context.tr('confirm_password_hint'),
                    title: context.tr('confirm_password'),
                    controller: confirmPassword,
                    textInputType: TextInputType.visiblePassword,
                    obscureText: true,
                    validator: (p0) {
                      if (!isRequiredTextValid(confirmPassword.text)) {
                        return StringApp.requiredField;
                      } else if (confirmPassword.text.length < 8) {
                        return StringApp.passwordLessDigit;
                      } else if (!isPasswordValid(confirmPassword.text)) {
                        return StringApp.passwordNotContainChar;
                      } else if (confirmPassword.text != newPassword.text) {
                        return StringApp.passwordNotMatch;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  buttonAuth(
                    loading: state.loading,
                    title: context.tr('reset_password'),
                    onTap: () {
                      if (_key.currentState!.validate()) {
                        context.read<AuthCubit>().resetPassword(
                          ResetPasswordRequestModel(
                            email: widget.email,
                            otpCode: otp.text,
                            newPassword: newPassword.text,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
