import 'dart:io';

import 'package:device_preview/device_preview.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/controller/auth_cubit.dart';
import 'package:tulip/controller/network_cubit.dart';
import 'package:tulip/controller/cart_cubit.dart';
import 'package:tulip/controller/cart_state.dart';
import 'package:tulip/controller/categories_cubit.dart';
import 'package:tulip/controller/checkout_cubit.dart';
import 'package:tulip/controller/checkout_state.dart';
import 'package:tulip/controller/favorites_cubit.dart';
import 'package:tulip/controller/favorites_state.dart';
import 'package:tulip/controller/home_cubit.dart';
import 'package:tulip/controller/notifications_cubit.dart';
import 'package:tulip/controller/orders_cubit.dart';
import 'package:tulip/controller/orders_state.dart';
import 'package:tulip/controller/products_cubit.dart';
import 'package:tulip/controller/profile_cubit.dart';
import 'package:tulip/controller/profile_state.dart';
import 'package:tulip/controller/shopping_tools_cubit.dart';
import 'package:tulip/controller/app_settings_cubit.dart';
import 'package:tulip/controller/app_settings_state.dart';
import 'package:tulip/controller/update_cubit.dart';
import 'package:tulip/controller/update_state.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/widgets/update_dialog.dart';
import 'package:tulip/firebase_options.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tulip/route/navigation_server.dart';
import 'package:tulip/route/router_manager.dart';
import 'package:tulip/screen/startup/startup_settings_screen.dart';
import 'package:tulip/utils/fcm/fcm.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:tulip/utils/theme/theme_manager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = MyHttpOverrides();
  await GetStorage.init();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(
    NotificationService.firebaseMessagingBackgroundHandler,
  );
  await NotificationService().init();

  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.path,
      fallbackLocale: AppLocales.ar,
      startLocale: Locale(AppStorage.lang),
      child: DevicePreview(
        builder:
            (context) => BlocProvider(
              create: (_) => NetworkCubit(),
              child: const MyApp(),
            ),
        // Must stay off in release builds (App Store rejects the preview frame).
        enabled: !kReleaseMode,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = MockCatalogRepository();
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (context) => AuthCubit()),
        BlocProvider<HomeCubit>(
          create: (context) => HomeCubit(repository: repository),
        ),
        BlocProvider<ProductsCubit>(
          create: (context) => ProductsCubit(repository: repository),
        ),
        BlocProvider<CategoriesCubit>(
          create: (context) => CategoriesCubit(repository: repository),
        ),
        BlocProvider<CartCubit>(create: (context) => CartCubit()),
        BlocProvider<CheckoutCubit>(create: (context) => CheckoutCubit()),
        BlocProvider<FavoritesCubit>(create: (context) => FavoritesCubit()),
        BlocProvider<OrdersCubit>(create: (context) => OrdersCubit()),
        BlocProvider<NotificationsCubit>(
          create: (context) => NotificationsCubit(),
        ),
        BlocProvider<ProfileCubit>(
          create: (context) => ProfileCubit(repository: repository),
        ),
        BlocProvider<AppSettingsCubit>(create: (context) => AppSettingsCubit()),
        BlocProvider<ShoppingToolsCubit>(
          create: (context) => ShoppingToolsCubit(repository: repository),
        ),
        // Not started here: checkForUpdate() runs once RootApp (the home
        // shell) mounts, so the dialog isn't wiped out by the ToRemoveAll
        // navigations that happen during Startup -> Splash -> Root/Login.
        BlocProvider<UpdateCubit>(create: (context) => UpdateCubit()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<CartCubit, CartState>(
            listenWhen:
                (previous, current) => previous.message != current.message,
            listener: (context, state) {
              if (state.message != null &&
                  state.message != 'added_cart_message') {
                showMessage(state.message!, value: true);
              }
            },
          ),
          BlocListener<FavoritesCubit, FavoritesState>(
            listenWhen:
                (previous, current) =>
                    previous.message != current.message ||
                    previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.message != null) {
                showMessage(context.tr(state.message!), value: true);
              }
              if (state.errorMessage != null) {
                showMessage(context.tr(state.errorMessage!), value: false);
              }
            },
          ),
          BlocListener<CheckoutCubit, CheckoutState>(
            listenWhen:
                (previous, current) =>
                    previous.message != current.message ||
                    previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.message != null) {
                showMessage(context.tr(state.message!), value: true);
              }
              if (state.errorMessage != null) {
                showMessage(context.tr(state.errorMessage!), value: false);
              }
            },
          ),
          BlocListener<UpdateCubit, UpdateState>(
            listenWhen:
                (previous, current) =>
                    current.status == UpdateStatus.updateAvailable &&
                    previous != current,
            listener: (context, state) {
              final navigatorContext =
                  NavigationService.navigatorKey.currentContext;
              if (navigatorContext == null || state.info == null) return;
              showUpdateDialog(
                navigatorContext,
                info: state.info!,
                isForce: state.isForce,
              );
            },
          ),
          BlocListener<OrdersCubit, OrdersState>(
            listenWhen:
                (previous, current) => previous.message != current.message,
            listener: (context, state) {
              if (state.message != null) {
                showMessage(state.message!, value: true);
              }
            },
          ),
          BlocListener<ProfileCubit, ProfileState>(
            listenWhen:
                (previous, current) =>
                    previous.message != current.message ||
                    previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.message != null) {
                showMessage(context.tr(state.message!), value: true);
              }
              if (state.errorMessage != null) {
                showMessage(context.tr(state.errorMessage!), value: false);
              }
            },
          ),
        ],
        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, settings) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                title: AppStorage.appName ?? 'T Store',
                theme: getApplicationTheme(),
                darkTheme: getDarkApplicationTheme(),
                themeMode: settings.themeMode,
                locale: settings.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: const StartupSettingsScreen(),
                navigatorKey: NavigationService.navigatorKey,
                onGenerateRoute: AppRouter.generateRoute,
              ),
            );
          },
        ),
      ),
    );
  }
}
