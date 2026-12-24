import 'package:tulip/controller/auth_cubit.dart';
import 'package:tulip/core/data/request/auth/signup_request.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/kuwait_phone_field.dart';
import 'package:tulip/screen/auth/widget_auth.dart';
import 'package:tulip/utils/global_function/validation.dart';
import 'package:tulip/utils/services/string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController firstName = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController cPassword = TextEditingController();
  final TextEditingController phone = TextEditingController();

  final _key = GlobalKey<FormState>();
  late AuthCubit authCubit;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    authCubit.closeAllLoading();
  }

  @override
  void dispose() {
    firstName.dispose();
    email.dispose();
    password.dispose();
    cPassword.dispose();
    phone.dispose();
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
          child: Form(
            key: _key,
            child: authCard(
              context: context,
              title: context.tr('create_account'),
              subtitle: context.tr('auth_signup_subtitle'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: formAuth(
                          context,
                          hint: context.tr('first_name_hint'),
                          title: context.tr('first_name'),
                          controller: firstName,
                          textInputType: TextInputType.name,
                          validator: (p0) {
                            if (!isRequiredTextValid(firstName.text)) {
                              return StringApp.requiredField;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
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
                  KuwaitPhoneField(
                    controller: phone,
                    label: context.tr('phone_number'),
                    hint: context.tr('phone_hint'),
                    showLabelAbove: true,
                  ),
                  const SizedBox(height: 20),
                  formAuth(
                    context,
                    hint: context.tr('auth_password_hint'),
                    title: context.tr('password'),
                    prefixIcon: "assets/icons/lock.svg",
                    obscureText: state.obscureText,
                    ontapIcon: () {
                      authCubit.showUnShowPassword();
                    },
                    textInputType: TextInputType.visiblePassword,
                    pathIcon: "assets/icons/eye.svg",
                    controller: password,
                    validator: (p0) {
                      if (!isRequiredTextValid(password.text)) {
                        return StringApp.requiredField;
                      } else if (password.text.length < 8) {
                        return StringApp.passwordLessDigit;
                      } else if (!isPasswordValid(password.text)) {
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
                    prefixIcon: "assets/icons/lock.svg",
                    obscureText: state.obscureText,
                    ontapIcon: () {
                      authCubit.showUnShowPassword();
                    },
                    textInputType: TextInputType.visiblePassword,
                    pathIcon: "assets/icons/eye.svg",
                    controller: cPassword,
                    validator: (p0) {
                      if (!isRequiredTextValid(cPassword.text)) {
                        return StringApp.requiredField;
                      } else if (cPassword.text.length < 8) {
                        return StringApp.passwordLessDigit;
                      } else if (!isPasswordValid(cPassword.text)) {
                        return StringApp.passwordNotContainChar;
                      } else if (cPassword.text != password.text) {
                        return StringApp.passwordNotMatch;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),
                  buttonAuth(
                    loading: state.loading,
                    onTap: () {
                      if (_key.currentState!.validate()) {
                        authCubit.signup(
                          SignupRequestModel(
                            fName: firstName.text,

                            phoneNumber: formatKuwaitPhoneNumber(phone.text),
                            email: email.text.trim(),
                            password: password.text,
                            confirmPassword: cPassword.text,
                          ),
                        );
                      }
                    },
                    title: context.tr('create_account'),
                  ),
                  const SizedBox(height: 18),
                  AuthFooterLink(
                    text: context.tr('have_account'),
                    actionText: context.tr('login'),
                    onTap: () {
                      Navigator.pop(context);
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
