import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/core/widgets/directional_arrow_icon.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gradient hero header for account/settings style screens.
class AccountHeaderShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool canBack;
  final Widget? trailing;

  const AccountHeaderShell({
    super.key,
    required this.title,
    this.subtitle,
    this.canBack = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final onBrand = ColorManager.onPrimary;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppDesign.brandGradient(),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppDesign.radiusXl + 4),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            const Positioned.fill(child: HeroOrbs()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppDesign.gutter,
                MediaQuery.of(context).padding.top + AppDesign.space12,
                AppDesign.gutter,
                AppDesign.space24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (canBack || trailing != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppDesign.space16),
                      child: Row(
                        children: [
                          if (canBack)
                            Material(
                              color: Colors.white.withValues(alpha: .16),
                              shape: const CircleBorder(),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.maybePop(context),
                                child: SizedBox(
                                  width: AppDesign.minTouchTarget,
                                  height: AppDesign.minTouchTarget,
                                  child: Center(
                                    child: DirectionalBackIcon(
                                      color: onBrand,
                                      size: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          const Spacer(),
                          if (trailing != null) trailing!,
                        ],
                      ),
                    ),
                  Reveal(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: onBrand,
                          fontSize: 29,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  if (subtitle?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(height: AppDesign.space4),
                    Reveal(
                      index: 1,
                      child: Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: onBrand.withValues(alpha: .92),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grouped list: small label above a bordered card, hairline dividers
/// between rows.
class AccountSection extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const AccountSection({
    super.key,
    this.title,
    required this.children,
    this.padding = const EdgeInsets.symmetric(vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1 && children[i] is AccountTile) {
        rows.add(
          Divider(
            height: 1,
            indent: 68,
            endIndent: 16,
            color: AppDesign.borderColor(context),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title?.trim().isNotEmpty ?? false) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                title!,
                style: TextStyle(
                  color: AppDesign.strongText(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
        Container(
          width: double.infinity,
          padding: padding,
          clipBehavior: Clip.antiAlias,
          decoration: AppDesign.cardDecoration(context),
          child: Column(children: rows),
        ),
      ],
    );
  }
}

class AccountTile extends StatelessWidget {
  final AppIconName icon;
  final String title;
  final String? subtitle;
  final String? value;
  final bool selected;
  final bool danger;
  final bool loading;
  final bool showArrow;
  final Widget? trailing;
  final VoidCallback? onTap;

  const AccountTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.selected = false,
    this.danger = false,
    this.loading = false,
    this.showArrow = true,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);
    final tint =
        danger ? theme.colorScheme.error : AppDesign.accentText(context);

    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        color: selected ? AppDesign.softSurface(context) : Colors.transparent,
        child: InkWell(
          onTap: loading ? null : onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: AppDesign.motion(context, AppDesign.normal),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient:
                        selected && !danger ? AppDesign.brandGradient() : null,
                    color:
                        danger
                            ? theme.colorScheme.error.withValues(alpha: .1)
                            : AppDesign.softSurface(context),
                    borderRadius: BorderRadius.circular(AppDesign.radiusSm),
                  ),
                  child: AppIcon(
                    icon,
                    size: 20,
                    color: selected && !danger ? ColorManager.onPrimary : tint,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: danger ? theme.colorScheme.error : strong,
                          fontSize: 15,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle?.trim().isNotEmpty ?? false) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: muted,
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (loading)
                  SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: tint,
                    ),
                  )
                else if (trailing != null)
                  trailing!
                else if (value?.trim().isNotEmpty ?? false) ...[
                  Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (showArrow) ...[
                    const SizedBox(width: 8),
                    DirectionalNextIcon(color: muted, size: 14),
                  ],
                ] else if (showArrow)
                  DirectionalNextIcon(color: muted, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AccountSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Switch(value: value, onChanged: onChanged);
  }
}

class AccountAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;

  const AccountAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final initials =
        name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    final initialsText = Center(
      child: Text(
        initials,
        style: TextStyle(
          color: ColorManager.onPrimary,
          fontSize: size * .4,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppDesign.brandGradient(),
        borderRadius: BorderRadius.circular(size * .3),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: AppDesign.brandShadow(alpha: .3),
      ),
      clipBehavior: Clip.antiAlias,
      child:
          imageUrl == null || imageUrl!.trim().isEmpty
              ? initialsText
              : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => initialsText,
              ),
    );
  }
}
