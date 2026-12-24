import 'package:tulip/core/local_storage/app_storage.dart';

class ApiHeaders {
  static Map<String, String> headers({bool withAuth = true}) {
    final token = AppStorage.token;

    return {
      'Accept': 'application/json',
      'Accept-Language': AppStorage.lang,
      'Content-Type': 'application/json',
      if (withAuth && token != null) 'Authorization': 'Bearer $token',
    };
  }
}
