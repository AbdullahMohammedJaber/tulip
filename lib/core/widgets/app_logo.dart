import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final BoxFit fit;

  const AppLogo({super.key, required this.size, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    final logoUrl = AppStorage.appLogoUrl;
    if (logoUrl != null) {
      return Image.network(
        logoUrl,
        width: size,
        height: size,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: size * .32,
              height: size * .32,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder:
            (_, __, ___) => Image.asset(
              'assets/images/app_logo.png',
              width: size,
              height: size,
              fit: fit,
            ),
      );
    }

    return Image.asset(
      'assets/images/app_logo.png',
      width: size,
      height: size,
      fit: fit,
    );
  }
}
