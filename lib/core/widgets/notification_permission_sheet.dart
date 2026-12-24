import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/sheet_handle.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:flutter/material.dart';

/// Rationale sheet shown before the native notification-permission prompt so
/// the user understands why we're asking. Returns `true` when the user opts
/// to enable notifications, `false` when they dismiss/decline.
Future<bool> showNotificationPermissionSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isDismissible: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: AppDesign.space24),
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  color: AppDesign.softSurface(sheetContext),
                  borderRadius: BorderRadius.circular(AppDesign.radiusXl),
                ),
                child: AppIcon(
                  AppIconName.notification,
                  color: AppDesign.accentText(sheetContext),
                  size: 28,
                ),
              ),
              const SizedBox(height: AppDesign.space16),
              Text(
                sheetContext.tr('notification_permission_title'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppDesign.strongText(sheetContext),
                ),
              ),
              const SizedBox(height: AppDesign.space8),
              Text(
                sheetContext.tr('notification_permission_message'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppDesign.mutedText(sheetContext),
                ),
              ),
              const SizedBox(height: AppDesign.space24),
              ButtonWidget(
                title: sheetContext.tr('notification_permission_enable'),
                onTap: () => Navigator.pop(sheetContext, true),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext, false),
                style: TextButton.styleFrom(
                  foregroundColor: AppDesign.mutedText(sheetContext),
                ),
                child: Text(sheetContext.tr('notification_permission_later')),
              ),
            ],
          ),
        ),
      );
    },
  );

  return result ?? false;
}
