import 'package:tulip/core/models/product_model.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/screen/auth/create_account.dart';
import 'package:tulip/screen/auth/login_screen.dart';
import 'package:tulip/screen/auth/reset_password.dart';
import 'package:tulip/screen/auth/verification_code_screen.dart';
import 'package:tulip/screen/cart/cart_screen.dart';
import 'package:tulip/screen/category/all_categories_screen.dart';
import 'package:tulip/screen/favorites/favorites_screen.dart';
import 'package:tulip/screen/home/home_screen2.dart';
import 'package:tulip/screen/notifications/notifications_screen.dart';
import 'package:tulip/screen/orders/orders_screen.dart';
import 'package:tulip/screen/payment/payment_webview_screen.dart';
import 'package:tulip/screen/product/all_product.dart';
import 'package:tulip/screen/product/product_details_screen.dart';
import 'package:tulip/screen/root/root_app.dart';
import 'package:tulip/screen/setting/setting_screen.dart';
import 'package:tulip/screen/setting/static_info_screen.dart';
import 'package:tulip/screen/splash/splash_screen.dart';
import 'package:tulip/screen/tools/compare_screen.dart';
import 'package:tulip/screen/tools/price_watch_screen.dart';
import 'package:tulip/screen/tools/recently_viewed_screen.dart';
import 'package:tulip/screen/tools/shopping_lists_screen.dart';
import 'package:tulip/screen/tools/smart_shopping_screen.dart';
import 'package:tulip/screen/tools/spending_insights_screen.dart';
import 'package:flutter/material.dart';

class NavigationService {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static Widget getPage(String routeName, [Object? arguments]) {
    switch (routeName) {
      case AppRoutes.splash:
        return SplashScreen();
      case AppRoutes.homeScreenT:
        return HomeScreen2();
      case AppRoutes.settingsScreen:
        return SettingScreen();
      case AppRoutes.privacyPolicy:
        return StaticInfoScreen(
          titleKey: 'privacy_policy',
          bodyKey: 'privacy_policy_body',
          cmsSection: CmsSection.privacyPolicy,
        );
      case AppRoutes.termsOfUse:
        return StaticInfoScreen(
          titleKey: 'terms_of_use',
          bodyKey: 'terms_body',
          cmsSection: CmsSection.termsConditions,
        );
      case AppRoutes.aboutUs:
        return StaticInfoScreen(
          titleKey: 'about_us',
          bodyKey: 'about_us_body',
          cmsSection: CmsSection.aboutUs,
        );
      case AppRoutes.contactUs:
        return StaticInfoScreen(
          titleKey: 'contact_us',
          bodyKey: 'contact_us_body',
          showContactLinks: true,
        );
      case AppRoutes.login:
        return LoginScreen();

      case AppRoutes.resetPasswordScreen:
        return ResetPasswordScreen();
      case AppRoutes.resetPasswordCodeScreen:
        return ResetPasswordCodeScreen(email: arguments as String? ?? '');
      case AppRoutes.verificationCodeScreen:
        return VerificationCodeScreen(email: arguments as String? ?? '');
      case AppRoutes.createAccountScreen:
        return CreateAccountScreen();
      case AppRoutes.root:
        return RootApp();
      case AppRoutes.allProduct:
        final args =
            arguments is AllProductScreenArgs
                ? arguments
                : const AllProductScreenArgs();
        return AllProductScreen(
          showBackButton: args.showBackButton,
          categoryId: args.categoryId,
          initialQuery: args.initialQuery,
        );
      case AppRoutes.categories:
        return AllCategoriesScreen();
      case AppRoutes.cart:
        return CartScreen(showBackButton: true);
      case AppRoutes.productDetails:
        return ProductDetailsScreen(product: arguments as ProductModel);
      case AppRoutes.favorites:
        return FavoritesScreen();
      case AppRoutes.orders:
        return OrdersScreen();
      case AppRoutes.notifications:
        return NotificationsScreen();
      case AppRoutes.paymentWebView:
        return PaymentWebViewScreen(paymentUrl: arguments as String? ?? '');
      case AppRoutes.smartShopping:
        return const SmartShoppingScreen();
      case AppRoutes.priceWatch:
        return const PriceWatchScreen();
      case AppRoutes.shoppingLists:
        return const ShoppingListsScreen();
      case AppRoutes.shoppingListDetails:
        return ShoppingListDetailsScreen(listId: arguments as String? ?? '');
      case AppRoutes.compare:
        return const CompareScreen();
      case AppRoutes.recentlyViewed:
        return const RecentlyViewedScreen();
      case AppRoutes.spendingInsights:
        return const SpendingInsightsScreen();
      default:
        return const LoginScreen();
    }
  }
}
