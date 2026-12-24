import 'package:tulip/core/data/request/auth/confirm_email_request.dart';
import 'package:tulip/core/data/request/auth/external_login_request.dart';
import 'package:tulip/core/data/request/auth/forgot_password_request.dart';
import 'package:tulip/core/data/request/auth/login_request.dart';
import 'package:tulip/core/data/request/auth/resend_otp_request.dart';
import 'package:tulip/core/data/request/auth/reset_password_request.dart';
import 'package:tulip/core/data/request/auth/signup_request.dart';
import 'package:tulip/core/data/request/auth/verify_reset_code_request.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/result.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';

abstract class AuthDataSurce {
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

class AuthDataSurceImpl extends AuthDataSurce {
  HttpClient httpClient;
  AuthDataSurceImpl(this.httpClient);
  @override
  Future<ApiResult<Map<String, dynamic>>> login({
    required LoginRequestModel loginRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.login,
      method: RequestMethode.POST.name,
      data: loginRequestModel.toJson(),
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> signup({
    required SignupRequestModel signupRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.signup,
      method: RequestMethode.POST.name,
      data: signupRequestModel.toJson(),
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> confirmEmail({
    required ConfirmEmailRequestModel confirmEmailRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.confirmEmail,
      method: RequestMethode.POST.name,
      queryParameters: {
        'email': confirmEmailRequestModel.email,
        'code': confirmEmailRequestModel.otp,
      },
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resendOtp({
    required ResendOtpRequestModel resendOtpRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.resendOtp,
      method: RequestMethode.POST.name,
      data: resendOtpRequestModel.toJson(),
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> forgotPassword({
    required ForgotPasswordRequestModel forgotPasswordRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.forgotPassword,
      method: RequestMethode.POST.name,
      queryParameters: {'email': forgotPasswordRequestModel.email},
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> verifyResetCode({
    required VerifyResetCodeRequestModel verifyResetCodeRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.verifyResetCode,
      method: RequestMethode.POST.name,
      data: verifyResetCodeRequestModel.toJson(),
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required ResetPasswordRequestModel resetPasswordRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.resetPassword,
      method: RequestMethode.POST.name,
      data: resetPasswordRequestModel.toJson(),
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> externalLogin({
    required ExternalLoginRequestModel externalLoginRequestModel,
  }) async {
    return await httpClient.request(
      path: ApiService.externalLogin,
      method: RequestMethode.POST.name,
      data: externalLoginRequestModel.toJson(),
      withAuth: false,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount() async {
    return await httpClient.request(
      path: ApiService.deleteMyAccount,
      method: RequestMethode.POST.name,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  }) async {
    return await httpClient.request(
      path: ApiService.logout,
      method: RequestMethode.POST.name,
      queryParameters: {'RefreshToken': refreshToken},
    );
  }
}
