import 'package:tulip/controller/auth_cubit.dart';
import 'package:tulip/core/data/request/auth/login_request.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/auth/widget_auth.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/global_function/validation.dart';
import 'package:tulip/utils/services/string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  final _key = GlobalKey<FormState>();
  late AuthCubit authCubit;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    authCubit.closeAllLoading();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {},
      builder: (context, state) {
        return authScreenScaffold(
          context: context,
          showBack: false,
          child: Form(
            key: _key,
            child: authCard(
              context: context,
              title: context.tr('auth_welcome_back'),
              subtitle: context.tr('auth_login_subtitle'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  formAuth(
                    context,
                    hint: context.tr('auth_email_hint'),
                    title: context.tr('email_address'),
                    prefixIcon: "assets/icons/sms.svg",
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
                  const SizedBox(height: 20),
                  formAuth(
                    context,
                    hint: context.tr('auth_password_hint'),
                    title: context.tr('password'),
                    prefixIcon: "assets/icons/lock.svg",
                    pathIcon: "assets/icons/eye.svg",
                    ontapIcon: () {
                      authCubit.showUnShowPassword();
                    },
                    obscureText: state.obscureText,
                    controller: password,
                    textInputType: TextInputType.visiblePassword,
                    validator: (p0) {
                      if (!isRequiredTextValid(password.text)) {
                        return StringApp.requiredField;
                      } else if (password.text.length < 8) {
                        return StringApp.passwordLessDigit;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () {
                        ToWithFade(AppRoutes.resetPasswordScreen);
                      },
                      child: Text(context.tr('forgot_password')),
                    ),
                  ),
                  const SizedBox(height: 12),
                  buttonAuth(
                    loading: state.loading,
                    onTap: () {
                      if (_key.currentState!.validate()) {
                        authCubit.login(
                          LoginRequestModel(
                            email: email.text.trim(),
                            password: password.text,
                          ),
                        );
                      }
                    },
                    title: context.tr('login'),
                  ),
                  const SizedBox(height: 12),
                  ButtonWidgetBorder(
                    title: context.tr('continue_as_guest'),
                    onTap: () => ToRemoveAll(AppRoutes.root),
                  ),
                  const SizedBox(height: 16),
                  AuthFooterLink(
                    text: context.tr('dont_have_account'),
                    actionText: context.tr('sign_up'),
                    onTap: () {
                      ToWithFade(AppRoutes.createAccountScreen);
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
