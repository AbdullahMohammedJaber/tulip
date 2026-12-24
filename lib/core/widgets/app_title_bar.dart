import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/directional_arrow_icon.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand gradient title bar for inner screens, rounded bottom edge, white
/// title and a translucent back button.
class AppTitleBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool canBack;
  final List<Widget>? actions;

  const AppTitleBar({
    super.key,
    required this.title,
    this.canBack = true,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final onBrand = ColorManager.onPrimary;

    return AppBar(
      toolbarHeight: 68,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      automaticallyImplyLeading: false,
      leadingWidth: 68,
      iconTheme: IconThemeData(color: onBrand),
      actionsIconTheme: IconThemeData(color: onBrand),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppDesign.radiusXl),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(gradient: AppDesign.brandGradient()),
        child: const HeroOrbs(intensity: .8),
      ),
      leading:
          canBack
              ? Center(
                child: TitleBarButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => Navigator.maybePop(context),
                  background: Colors.white.withValues(alpha: .16),
                  borderColor: Colors.white.withValues(alpha: .22),
                  child: DirectionalBackIcon(size: 15, color: onBrand),
                ),
              )
              : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: onBrand,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      centerTitle: true,
      actions: [...?actions, const SizedBox(width: 8)],
    );
  }
}

/// 44px bordered square button used in title bars and headers.
class TitleBarButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? background;
  final Color? borderColor;

  const TitleBarButton({
    super.key,
    required this.child,
    required this.onTap,
    this.tooltip,
    this.background,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: background ?? AppDesign.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.radiusPill),
        side: BorderSide(color: borderColor ?? AppDesign.borderColor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: AppDesign.minTouchTarget,
          height: AppDesign.minTouchTarget,
          child: Center(child: child),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
