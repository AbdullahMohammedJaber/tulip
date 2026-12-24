import 'package:tulip/core/data/request/auth/confirm_email_request.dart';
import 'package:tulip/core/data/request/auth/external_login_request.dart';
import 'package:tulip/core/data/request/auth/forgot_password_request.dart';
import 'package:tulip/core/data/request/auth/login_request.dart';
import 'package:tulip/core/data/request/auth/resend_otp_request.dart';
import 'package:tulip/core/data/request/auth/reset_password_request.dart';
import 'package:tulip/core/data/request/auth/signup_request.dart';
import 'package:tulip/core/data/request/auth/verify_reset_code_request.dart';
import 'package:tulip/core/domain/repo/auth/auth_repo.dart';
import 'package:tulip/core/server/result.dart';

class AuthUseCase {
  AuthRepoImpl authRepoImpl;
  AuthUseCase(this.authRepoImpl);

  Future<ApiResult<Map<String, dynamic>>> login({
    required LoginRequestModel loginRequestModel,
  }) async {
    return authRepoImpl.login(loginRequestModel: loginRequestModel);
  }

  Future<ApiResult<Map<String, dynamic>>> signup({
    required SignupRequestModel signupRequestModel,
  }) async {
    return authRepoImpl.signup(signupRequestModel: signupRequestModel);
  }

  Future<ApiResult<Map<String, dynamic>>> confirmEmail({
    required ConfirmEmailRequestModel confirmEmailRequestModel,
  }) async {
    return authRepoImpl.confirmEmail(
      confirmEmailRequestModel: confirmEmailRequestModel,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> resendOtp({
    required ResendOtpRequestModel resendOtpRequestModel,
  }) async {
    return authRepoImpl.resendOtp(resendOtpRequestModel: resendOtpRequestModel);
  }

  Future<ApiResult<Map<String, dynamic>>> forgotPassword({
    required ForgotPasswordRequestModel forgotPasswordRequestModel,
  }) async {
    return authRepoImpl.forgotPassword(
      forgotPasswordRequestModel: forgotPasswordRequestModel,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> verifyResetCode({
    required VerifyResetCodeRequestModel verifyResetCodeRequestModel,
  }) async {
    return authRepoImpl.verifyResetCode(
      verifyResetCodeRequestModel: verifyResetCodeRequestModel,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required ResetPasswordRequestModel resetPasswordRequestModel,
  }) async {
    return authRepoImpl.resetPassword(
      resetPasswordRequestModel: resetPasswordRequestModel,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> externalLogin({
    required ExternalLoginRequestModel externalLoginRequestModel,
  }) async {
    return authRepoImpl.externalLogin(
      externalLoginRequestModel: externalLoginRequestModel,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> deleteMyAccount() async {
    return authRepoImpl.deleteMyAccount();
  }

  Future<ApiResult<Map<String, dynamic>>> logout({
    required String refreshToken,
  }) async {
    return authRepoImpl.logout(refreshToken: refreshToken);
  }
}
