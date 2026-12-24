import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/update_cubit.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_dialog.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/glass_container.dart';
import 'package:tulip/screen/cart/cart_screen.dart';
import 'package:tulip/screen/favorites/favorites_screen.dart';
import 'package:tulip/screen/home/home_screen2.dart';
import 'package:tulip/screen/profile/profile_screen.dart';
import 'package:tulip/screen/root/bottom_bar_widget.dart';
import 'package:tulip/screen/setting/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RootApp extends StatefulWidget {
  const RootApp({super.key});

  @override
  State<RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<RootApp> {
  int index = 3;
  final List<Widget> screen = const [
    ProfileScreen(),
    CartScreen(),
    FavoritesScreen(),
    HomeScreen2(),
    SettingScreen(showBackButton: false),
  ];

  @override
  void initState() {
    super.initState();
    // Runs once the home shell has actually landed on screen, so the update
    // dialog isn't cleared by a ToRemoveAll navigation still in flight.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UpdateCubit>().checkForUpdate();
      context.read<ShoppingToolsCubit>().refreshWatches();
    });
  }

  Future<void> _handleBackNavigation() async {
    final shouldExit = await showAppConfirmDialog(
      context,
      svgIcon: AppIconName.logout,
      title: context.tr('exit_app_title'),
      message: context.tr('exit_app_message'),
      confirmText: context.tr('exit_app_confirm'),
      cancelText: context.tr('cancel'),
      destructive: true,
    );

    if (shouldExit == true) SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackNavigation();
      },
      child: Scaffold(
        body: GlassBackground(
          child: AnimatedSwitcher(
            duration: AppDesign.motion(context, AppDesign.slow),
            switchInCurve: AppDesign.curve,
            switchOutCurve: Curves.easeIn,
            transitionBuilder:
                (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: .97, end: 1).animate(animation),
                    child: child,
                  ),
                ),
            child: KeyedSubtree(key: ValueKey(index), child: screen[index]),
          ),
        ),
        bottomNavigationBar: BottomBarWidget(
          initialIndex: index,
          callBack: (p0) {
            setState(() {
              index = p0;
            });
          },
        ),
      ),
    );
  }
}
