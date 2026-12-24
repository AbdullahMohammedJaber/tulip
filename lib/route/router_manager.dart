import 'package:tulip/route/navigation_server.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder:
          (_) => NavigationService.getPage(
            settings.name ?? '',
            settings.arguments,
          ),
    );
  }
}
