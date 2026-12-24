import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';

/// Composed empty / gated state: floating illustrated icon, message and an
/// optional primary action.
class EmptyState extends StatelessWidget {
  final AppIconName icon;
  final String message;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Reveal(child: _Illustration(icon: icon)),
              const SizedBox(height: AppDesign.space24),
              if (title != null) ...[
                Reveal(
                  index: 1,
                  child: Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: AppDesign.strongText(context),
                    ),
                  ),
                ),
                const SizedBox(height: AppDesign.space8),
              ],
              Reveal(
                index: 2,
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: AppDesign.mutedText(context),
                    fontWeight:
                        title == null ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppDesign.space24),
                Reveal(
                  index: 3,
                  child: ButtonWidget(
                    title: actionLabel,
                    onTap: onAction,
                    shine: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  final AppIconName icon;

  const _Illustration({required this.icon});

  @override
  Widget build(BuildContext context) {
    final soft = ColorManager.primaryColor;
    return SizedBox(
      width: 150,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: soft.withValues(alpha: .06),
            ),
          ),
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: soft.withValues(alpha: .10),
            ),
          ),
          FloatingBob(
            distance: 10,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                gradient: AppDesign.brandGradient(),
                borderRadius: BorderRadius.circular(AppDesign.radiusLg),
                boxShadow: AppDesign.brandShadow(alpha: .4),
              ),
              child: AppIcon(icon, size: 32, color: ColorManager.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
