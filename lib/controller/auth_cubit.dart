// ignore_for_file: depend_on_referenced_packages

import 'package:bloc/bloc.dart';
import 'package:tulip/core/data/request/auth/confirm_email_request.dart';
import 'package:tulip/core/data/request/auth/external_login_request.dart';
import 'package:tulip/core/data/request/auth/forgot_password_request.dart';
import 'package:tulip/core/data/request/auth/login_request.dart';
import 'package:tulip/core/data/request/auth/resend_otp_request.dart';
import 'package:tulip/core/data/request/auth/reset_password_request.dart';
import 'package:tulip/core/data/request/auth/signup_request.dart';
import 'package:tulip/core/data/request/auth/verify_reset_code_request.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/server/result.dart';
import 'package:tulip/core/user_case_state/user_case_state.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/route/navigation_server.dart';
import 'package:tulip/utils/fcm/fcm.dart';
import 'package:tulip/utils/services/string.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:meta/meta.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthState());

  closeAllLoading() {
    emit(AuthState.closeAllLoading());
  }

  Future<void> _performAuthRequest(
    Future<ApiResult<Map<String, dynamic>>> Function() request,
  ) async {
    emit(state.copyWith(loading: true));
    final result = await request();
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (data) {},
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  // TODO login functions
  Future<void> login(LoginRequestModel loginRequestModel) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.login(
      loginRequestModel: loginRequestModel,
    );
    emit(state.copyWith(loading: false));

    if (result.isSuccess && result.data != null) {
      final token = _extractToken(result.data!);
      if (token == null) {
        showMessage('Token not found', value: false);
        return;
      }

      await AppStorage.saveLogin(user: result.data!, token: token);
      await NotificationService().syncTokenWithServer();
      ToRemoveAll(AppRoutes.root);
    } else if (result.isFailed) {
      if (result.statusCode == 401) {
        await _resendOtpAndOpenVerification(loginRequestModel.email);
        return;
      }
      showMessage(
        result.message?.toString() ?? 'Something went wrong',
        value: false,
      );
    } else if (result.isNoInternet) {
      showMessage(StringApp.noInternet, value: false);
    }
  }

  // TODO signup functions
  Future<void> signup(SignupRequestModel signupRequestModel) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.signup(
      signupRequestModel: signupRequestModel,
    );
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (_) {
        _openVerification(signupRequestModel.email);
      },
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  Future<void> confirmEmail(
    ConfirmEmailRequestModel confirmEmailRequestModel,
  ) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.confirmEmail(
      confirmEmailRequestModel: confirmEmailRequestModel,
    );
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (_) {
        showMessage(_tr('email_verified_success'), value: true);
        ToRemoveAll(AppRoutes.login);
      },
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  Future<void> resendOtp(ResendOtpRequestModel resendOtpRequestModel) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.resendOtp(
      resendOtpRequestModel: resendOtpRequestModel,
    );
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (_) {
        showMessage(_tr('verification_code_sent'), value: true);
      },
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  Future<void> forgotPassword(
    ForgotPasswordRequestModel forgotPasswordRequestModel,
  ) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.forgotPassword(
      forgotPasswordRequestModel: forgotPasswordRequestModel,
    );
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (_) {
        showMessage(
          result.message?.toString() ?? _tr('verification_code_sent'),
          value: true,
        );
        ToWithFade(
          AppRoutes.resetPasswordCodeScreen,
          arguments: forgotPasswordRequestModel.email.toString(),
        );
      },
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  Future<void> verifyResetCode(
    VerifyResetCodeRequestModel verifyResetCodeRequestModel,
  ) async {
    await _performAuthRequest(
      () => UserCaseState().authUserCase.verifyResetCode(
        verifyResetCodeRequestModel: verifyResetCodeRequestModel,
      ),
    );
  }

  Future<void> resetPassword(
    ResetPasswordRequestModel resetPasswordRequestModel,
  ) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.resetPassword(
      resetPasswordRequestModel: resetPasswordRequestModel,
    );
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (_) {
        showMessage(
          result.message?.toString() ?? _tr('password_reset_success'),
          value: true,
        );
        ToRemoveAll(AppRoutes.login);
      },
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  Future<void> externalLogin(
    ExternalLoginRequestModel externalLoginRequestModel,
  ) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.externalLogin(
      externalLoginRequestModel: externalLoginRequestModel,
    );
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (data) async {
        await AppStorage.saveLogin(user: data, token: _extractToken(data));
        await NotificationService().syncTokenWithServer();
        ToRemoveAll(AppRoutes.root);
      },
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  showUnShowPassword() {
    bool show = !state.obscureText;
    emit(state.copyWith(obscureText: show));
  }

  String? _extractToken(Map<String, dynamic> data) {
    for (final key in [
      'token',
      'accessToken',
      'access_token',
      'jwt',
      'bearerToken',
    ]) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    for (final value in data.values) {
      if (value is Map) {
        final token = _extractToken(Map<String, dynamic>.from(value));
        if (token != null) return token;
      }
    }

    return null;
  }

  Future<void> _resendOtpAndOpenVerification(String email) async {
    emit(state.copyWith(loading: true));
    final result = await UserCaseState().authUserCase.resendOtp(
      resendOtpRequestModel: ResendOtpRequestModel(email: email),
    );
    emit(state.copyWith(loading: false));

    result.handle(
      onSuccess: (_) {
        showMessage(_tr('verification_code_sent'), value: true);
        _openVerification(email);
      },
      onFailed: (message) {
        showMessage(message, value: false);
      },
      onNoInternet: () {
        showMessage(StringApp.noInternet, value: false);
      },
    );
  }

  void _openVerification(String email) {
    ToWithFade(AppRoutes.verificationCodeScreen, arguments: email.trim());
  }

  String _tr(String key) {
    final context = NavigationService.navigatorKey.currentContext;
    return context?.tr(key) ?? key;
  }
}
