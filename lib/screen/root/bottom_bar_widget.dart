import 'dart:ui' as ui;

import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:tulip/utils/theme/font_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const int _homeIndex = 3;

/// Floating pill navigation with a gradient indicator that springs between
/// tabs and a live cart badge.
class BottomBarWidget extends StatefulWidget {
  final int initialIndex;
  final Function(int) callBack;

  const BottomBarWidget({
    super.key,
    required this.callBack,
    this.initialIndex = _homeIndex,
  });

  @override
  State<BottomBarWidget> createState() => _BottomBarWidgetState();
}

class _BottomBarWidgetState extends State<BottomBarWidget> {
  late int currentPage;

  @override
  void initState() {
    super.initState();
    currentPage = widget.initialIndex;
  }

  Future<void> _selectIndex(int index) async {
    if (!AppStorage.isLogin && (index == 1 || index == 2)) {
      await requireAuth(
        context,
        messageKey:
            index == 1
                ? 'auth_required_view_cart_message'
                : 'auth_required_wishlist_message',
      );
      return;
    }
    setState(() => currentPage = index);
    widget.callBack(currentPage);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == AppLocales.ar.languageCode;
    // Keeps the established slot order (profile, cart, home, wishlist,
    // settings) reading from the start edge.
    final direction = isArabic ? ui.TextDirection.ltr : ui.TextDirection.rtl;
    final selectedSlot = _items.indexWhere((item) => item.index == currentPage);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: AppDesign.surface(context),
            borderRadius: BorderRadius.circular(AppDesign.radiusPill),
            border:
                AppDesign.isDark(context)
                    ? Border.fromBorderSide(AppDesign.softBorder(context))
                    : null,
            boxShadow: AppDesign.softShadow(context, alpha: .12),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slotWidth = constraints.maxWidth / _items.length;
              final visualSlot =
                  direction == ui.TextDirection.ltr
                      ? selectedSlot
                      : _items.length - 1 - selectedSlot;

              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: AppDesign.motion(context, AppDesign.slow),
                    curve: AppDesign.spring,
                    left: visualSlot * slotWidth + (slotWidth - 52) / 2,
                    top: 9,
                    width: 52,
                    height: 34,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppDesign.brandGradient(),
                        borderRadius: BorderRadius.circular(17),
                        boxShadow: AppDesign.brandShadow(alpha: .30),
                      ),
                    ),
                  ),
                  Row(
                    textDirection: direction,
                    children: [
                      for (final item in _items)
                        Expanded(
                          child: _NavItem(
                            item: item,
                            selected: currentPage == item.index,
                            onTap: () => _selectIndex(item.index),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _BottomItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final duration = AppDesign.motion(context, AppDesign.normal);
    final label = context.tr(item.labelKey);
    final iconColor =
        selected ? ColorManager.onPrimary : AppDesign.mutedText(context);

    Widget icon = AnimatedScale(
      duration: AppDesign.motion(context, AppDesign.slow),
      curve: AppDesign.spring,
      scale: selected ? 1.12 : 1,
      child: AppIcon(
        selected && item.selectedIcon != null ? item.selectedIcon! : item.icon,
        size: 21,
        color: iconColor,
      ),
    );

    if (item.index == 1) {
      // Capture the plain icon first: the closure below captures the
      // variable, so referencing `icon` directly would make the BlocBuilder
      // contain itself and recurse until the stack overflows.
      final baseIcon = icon;
      icon = BlocBuilder<CartCubit, CartState>(
        buildWhen: (p, c) => p.totalItems != c.totalItems,
        builder:
            (context, state) => Stack(
              clipBehavior: Clip.none,
              children: [
                baseIcon,
                PositionedDirectional(
                  top: -8,
                  end: -12,
                  child: CountBadge(count: state.totalItems),
                ),
              ],
            ),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 34, child: Center(child: icon)),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: duration,
              style: TextStyle(
                color:
                    selected
                        ? AppDesign.accentText(context)
                        : AppDesign.mutedText(context),
                fontSize: 11.5,
                height: 1.1,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                fontFamily: FontConstants.fontFamily,
              ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomItem {
  final AppIconName icon;
  final AppIconName? selectedIcon;
  final String labelKey;
  final int index;

  const _BottomItem(
    this.icon,
    this.labelKey, {
    required this.index,
    this.selectedIcon,
  });
}

const _items = [
  _BottomItem(AppIconName.profile, 'nav_profile', index: 0),
  _BottomItem(AppIconName.cart, 'cart', index: 1),
  _BottomItem(AppIconName.home, 'home', index: _homeIndex),
  _BottomItem(
    AppIconName.heartOutline,
    'wishlist',
    index: 2,
    selectedIcon: AppIconName.heartFilled,
  ),
  _BottomItem(AppIconName.settings, 'settings', index: 4),
];
