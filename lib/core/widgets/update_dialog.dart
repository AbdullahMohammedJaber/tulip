import 'dart:io';

import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/update_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows the branded update prompt driven by the Firebase `/update` node.
/// When [isForce] is true the dialog cannot be dismissed (no back button, no
/// tap-outside, no "later" action) so the user must update to continue.
Future<void> showUpdateDialog(
  BuildContext context, {
  required UpdateModel info,
  required bool isForce,
}) {
  final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) == true;
  return showGeneralDialog(
    context: context,
    barrierDismissible: !isForce,
    barrierLabel: 'update',
    barrierColor: Colors.black.withValues(alpha: .5),
    transitionDuration: reduceMotion ? Duration.zero : AppDesign.slow,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return _UpdateDialog(info: info, isForce: isForce);
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppDesign.curve,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: .96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _UpdateDialog extends StatelessWidget {
  final UpdateModel info;
  final bool isForce;

  const _UpdateDialog({required this.info, required this.isForce});

  Future<void> _openStore() async {
    final storeUrl =
        (Platform.isIOS ? AppStorage.iosAppUrl : AppStorage.androidAppUrl)
            ?.trim();

    Uri? uri =
        storeUrl != null && storeUrl.isNotEmpty ? Uri.tryParse(storeUrl) : null;

    if (uri == null && Platform.isAndroid) {
      final packageInfo = await PackageInfo.fromPlatform();
      uri = Uri.tryParse(
        'https://play.google.com/store/apps/details?id=${packageInfo.packageName}',
      );
    }

    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final remoteVersion =
        Platform.isIOS ? info.versionIos : info.versionAndroid;
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);

    return PopScope(
      canPop: !isForce,
      // A real Material `Dialog` so descendant Text/Button widgets resolve
      // their ambient TextStyle correctly.
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  color: AppDesign.softSurface(context),
                  borderRadius: BorderRadius.circular(AppDesign.radiusXl),
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  color: AppDesign.accentText(context),
                  size: 30,
                ),
              ),
              const SizedBox(height: AppDesign.space20),
              Text(
                context.tr(
                  isForce ? 'update_required_title' : 'update_available_title',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: strong,
                ),
              ),
              const SizedBox(height: AppDesign.space8),
              Text(
                context.tr(
                  isForce
                      ? 'update_required_message'
                      : 'update_available_message',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, height: 1.5, color: muted),
              ),
              if (remoteVersion.trim().isNotEmpty) ...[
                const SizedBox(height: AppDesign.space12),
                Text(
                  '${context.tr('update_new_version_label')} $remoteVersion',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
              ],
              const SizedBox(height: AppDesign.space24),
              ButtonWidget(
                title: context.tr('update_now_button'),
                onTap: _openStore,
              ),
              if (!isForce) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(foregroundColor: muted),
                  child: Text(context.tr('update_later_button')),
                ),
              ] else
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
