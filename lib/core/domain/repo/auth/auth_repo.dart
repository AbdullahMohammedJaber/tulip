import 'package:tulip/core/data/request/auth/confirm_email_request.dart';
import 'package:tulip/core/data/request/auth/external_login_request.dart';
import 'package:tulip/core/data/request/auth/forgot_password_request.dart';
import 'package:tulip/core/data/remote/auth/auth_data_surce.dart';
import 'package:tulip/core/data/request/auth/login_request.dart';
import 'package:tulip/core/data/request/auth/resend_otp_request.dart';
import 'package:tulip/core/data/request/auth/reset_password_request.dart';
import 'package:tulip/core/data/request/auth/signup_request.dart';
import 'package:tulip/core/data/request/auth/verify_reset_code_request.dart';
import 'package:tulip/core/server/result.dart';
import 'package:tulip/utils/services/string.dart';

abstract class AuthRepo {
  Future<ApiResult<Map<String, dynamic>>> login({
    required LoginRequestModel loginRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> signup({
    required SignupRequestModel signupRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> confirmEmail({
    required ConfirmEmailRequestModel confirmEmailRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> resendOtp({
    required ResendOtpRequestModel resendOtpRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> forgotPassword({
    required ForgotPasswordRequestModel forgotPasswordRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> verifyResetCode({
    required VerifyResetCodeRequestModel verifyResetCodeRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required ResetPasswordRequestModel resetPasswordRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> externalLogin({
    required ExternalLoginRequestModel externalLoginRequestModel,
  });
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount();
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  });
}

class AuthRepoImpl extends AuthRepo {
  AuthDataSurceImpl authDataSurceImpl;
  AuthRepoImpl(this.authDataSurceImpl);

  Future<ApiResult<Map<String, dynamic>>> _perform(
    Future<ApiResult<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      final result = await request();
      if (result.isFailed) {
        return ApiResult.failed(
          message: result.message?.toString(),
          statusCode: result.statusCode,
        );
      } else if (result.isNoInternet) {
        return ApiResult.noInternet(message: StringApp.noInternet);
      } else {
        return ApiResult.success(
          result.data ?? <String, dynamic>{},
          statusCode: result.statusCode,
          message: result.message?.toString(),
        );
      }
    } catch (e) {
      return ApiResult.failed(message: e.toString());
    }
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> login({
    required LoginRequestModel loginRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.login(loginRequestModel: loginRequestModel),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> signup({
    required SignupRequestModel signupRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.signup(signupRequestModel: signupRequestModel),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> confirmEmail({
    required ConfirmEmailRequestModel confirmEmailRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.confirmEmail(
        confirmEmailRequestModel: confirmEmailRequestModel,
      ),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resendOtp({
    required ResendOtpRequestModel resendOtpRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.resendOtp(
        resendOtpRequestModel: resendOtpRequestModel,
      ),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> forgotPassword({
    required ForgotPasswordRequestModel forgotPasswordRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.forgotPassword(
        forgotPasswordRequestModel: forgotPasswordRequestModel,
      ),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> verifyResetCode({
    required VerifyResetCodeRequestModel verifyResetCodeRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.verifyResetCode(
        verifyResetCodeRequestModel: verifyResetCodeRequestModel,
      ),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required ResetPasswordRequestModel resetPasswordRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.resetPassword(
        resetPasswordRequestModel: resetPasswordRequestModel,
      ),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> externalLogin({
    required ExternalLoginRequestModel externalLoginRequestModel,
  }) async {
    return _perform(
      () => authDataSurceImpl.externalLogin(
        externalLoginRequestModel: externalLoginRequestModel,
      ),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount() async {
    return _perform(() => authDataSurceImpl.deleteMyAccount());
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  }) async {
    return _perform(() => authDataSurceImpl.logout(refreshToken: refreshToken));
  }
}
