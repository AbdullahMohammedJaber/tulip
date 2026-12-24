import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';

/// Shared rounded-corner shape for every dialog/bottom-sheet in the app so
/// they read as one consistent design system.
ShapeBorder appDialogShape({double radius = AppDesign.radiusXl}) {
  return RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
}

/// Confirmation dialog used for destructive/blocking actions (auth prompts,
/// logout, delete account, etc). Returns `true` when the user confirms.
Future<bool?> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
  required String cancelText,
  bool destructive = false,
  IconData? icon,
  AppIconName? svgIcon,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final accent =
          destructive ? theme.colorScheme.error : ColorManager.primaryStrong;
      final hasIcon = svgIcon != null || icon != null;

      return Dialog(
        shape: appDialogShape(),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasIcon) ...[
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(AppDesign.radiusMd),
                  ),
                  child:
                      svgIcon != null
                          ? AppIcon(svgIcon, color: accent, size: 22)
                          : Icon(icon, color: accent, size: 24),
                ),
                const SizedBox(height: AppDesign.space16),
              ],
              Text(
                title,
                style: TextStyle(
                  color: AppDesign.strongText(dialogContext),
                  fontSize: 18,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppDesign.space8),
              Text(
                message,
                style: TextStyle(
                  color: AppDesign.mutedText(dialogContext),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppDesign.space24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: _buttonPadding,
                      ),
                      child: _ButtonLabel(cancelText),
                    ),
                  ),
                  const SizedBox(width: AppDesign.space12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: _buttonPadding,
                        backgroundColor: accent,
                        foregroundColor:
                            destructive ? Colors.white : ColorManager.onPrimary,
                      ),
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: _ButtonLabel(confirmText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// The theme's wide button padding wraps labels onto two lines inside the
/// half-width dialog buttons, so the dialog uses a tighter one.
const _buttonPadding = EdgeInsets.symmetric(horizontal: 12);

/// Single-line, centered button label that shrinks to fit instead of
/// wrapping when the translation is long.
class _ButtonLabel extends StatelessWidget {
  final String text;

  const _ButtonLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }
}
