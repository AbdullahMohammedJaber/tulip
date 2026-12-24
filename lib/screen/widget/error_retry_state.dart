import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:flutter/material.dart';

/// Inline failure state: icon, plain-language message, retry action.
class ErrorRetryState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final bool center;

  const ErrorRetryState({
    super.key,
    required this.message,
    required this.onRetry,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDesign.space32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: AppDesign.surfaceMuted(context),
              borderRadius: BorderRadius.circular(AppDesign.radiusLg),
            ),
            child: Icon(
              Icons.wifi_off_rounded,
              size: 28,
              color: AppDesign.mutedText(context),
            ),
          ),
          const SizedBox(height: AppDesign.space16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppDesign.strongText(context),
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDesign.space16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: Text(context.tr('retry')),
            style: OutlinedButton.styleFrom(minimumSize: const Size(140, 48)),
          ),
        ],
      ),
    );

    if (center) return Center(child: content);
    return Padding(padding: const EdgeInsets.only(top: 48), child: content);
  }
}
