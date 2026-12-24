import 'dart:async';
import 'dart:ui' as ui;

import 'package:tulip/controller/auth_cubit.dart';
import 'package:tulip/core/data/request/auth/confirm_email_request.dart';
import 'package:tulip/core/data/request/auth/resend_otp_request.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/screen/auth/widget_auth.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/services/string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

class VerificationCodeScreen extends StatefulWidget {
  final String email;

  const VerificationCodeScreen({super.key, required this.email});

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen> {
  final _key = GlobalKey<FormState>();
  final focusNode = FocusNode();
  final pinInputController = TextEditingController();
  late Timer timer;
  int remainingTime = 60;

  void startTimer() {
    setState(() => remainingTime = 60);
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() => remainingTime--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    timer.cancel();
    focusNode.dispose();
    pinInputController.dispose();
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
              title: context.tr('check_your_email'),
              subtitle: context.tr(
                'verification_subtitle_email',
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
                      controller: pinInputController,
                      focusNode: focusNode,
                      defaultPinTheme: pinThemes.base,
                      errorPinTheme: pinThemes.error,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      validator: (value) {
                        if (pinInputController.text.isEmpty) {
                          return StringApp.requiredField;
                        } else if (pinInputController.text.length < 6) {
                          return context.tr('pin_incorrect');
                        }
                        return null;
                      },
                      hapticFeedbackType: HapticFeedbackType.lightImpact,
                      onCompleted: (pin) {
                        pinInputController.text = pin;
                        setState(() {});
                      },
                      focusedPinTheme: pinThemes.focused,
                      submittedPinTheme: pinThemes.submitted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed:
                          remainingTime == 0 && !state.loading
                              ? () {
                                timer.cancel();
                                context.read<AuthCubit>().resendOtp(
                                  ResendOtpRequestModel(email: widget.email),
                                );
                                startTimer();
                              }
                              : null,
                      child: Text(
                        remainingTime == 0
                            ? context.tr('resend_code')
                            : context.tr(
                              'resend_code_in',
                              namedArgs: {'seconds': remainingTime.toString()},
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ButtonWidget(
                    onTap: () {
                      if (_key.currentState!.validate()) {
                        context.read<AuthCubit>().confirmEmail(
                          ConfirmEmailRequestModel(
                            email: widget.email,
                            otp: pinInputController.text,
                          ),
                        );
                      }
                    },
                    title: state.loading ? true : context.tr('verification'),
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
