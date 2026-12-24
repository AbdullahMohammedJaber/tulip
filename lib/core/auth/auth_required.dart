import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_dialog.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:flutter/material.dart';

Future<bool> requireAuth(
  BuildContext context, {
  String messageKey = 'auth_required_message',
}) async {
  if (AppStorage.isLogin) return true;

  final shouldLogin = await showAppConfirmDialog(
    context,
    svgIcon: AppIconName.lock,
    title: context.tr('auth_required_title'),
    message: context.tr(messageKey),
    cancelText: context.tr('continue_as_guest'),
    confirmText: context.tr('login'),
  );

  if (shouldLogin == true && context.mounted) {
    ToWithFade(AppRoutes.login);
  }

  return false;
}
