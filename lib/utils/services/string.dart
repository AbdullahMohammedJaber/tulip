import 'package:easy_localization/easy_localization.dart';

class StringApp {
  StringApp._();

  static String messageCheckPrivacy =
      "You must agree to the privacy policy and terms of use".tr();
  static String requiredField = "The Field Required".tr();

  static String error = "Error".tr();

  static String passwordLessDigit = "The password less 8 digit".tr();

  static String passwordNotContainChar =
      "The password must be at least 8 characters and contain at least one letter"
          .tr();
  static String emailFalse = "Please enter a valid email".tr();
  static String phoneFalse = "Please enter a valid phone number".tr();
  static String passwordNotMatch = "Passwords do not match".tr();

  static String noInternet = "No Internet Connection".tr();

  static String noData = "No Data Found".tr();
}
