import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/auth/auth_required.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/controller/app_settings_cubit.dart';
import 'package:tulip/controller/app_settings_state.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/account/account_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingScreen extends StatelessWidget {
  final bool showBackButton;

  const SettingScreen({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          AccountHeaderShell(
            title: context.tr('settings'),
            canBack: showBackButton,
          ),
          Expanded(
            child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
              builder: (context, state) {
                final languageLabel =
                    state.locale.languageCode == 'ar'
                        ? context.tr('arabic')
                        : context.tr('english');
                final themeLabel =
                    state.isDarkMode
                        ? context.tr('dark_mode')
                        : context.tr('light_mode');

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    Reveal(
                      child: AccountSection(
                        title: context.tr('smart_shopping'),
                        children: [
                          AccountTile(
                            icon: AppIconName.storefront,
                            title: context.tr('smart_shopping'),
                            subtitle: context.tr('smart_shopping_subtitle'),
                            onTap: () => ToWithFade(AppRoutes.smartShopping),
                          ),
                          AccountTile(
                            icon: AppIconName.notification,
                            title: context.tr('price_watch'),
                            onTap: () => ToWithFade(AppRoutes.priceWatch),
                          ),
                          AccountTile(
                            icon: AppIconName.order,
                            title: context.tr('spending_insights'),
                            onTap: () async {
                              if (!await requireAuth(
                                context,
                                messageKey: 'auth_required_message',
                              )) {
                                return;
                              }
                              ToWithFade(AppRoutes.spendingInsights);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Reveal(
                      index: 1,
                      child: AccountSection(
                        title: context.tr('settings'),
                        children: [
                          AccountTile(
                            icon: AppIconName.order,
                            title: context.tr('orders'),
                            onTap: () async {
                              if (!await requireAuth(
                                context,
                                messageKey: 'auth_required_message',
                              )) {
                                return;
                              }
                              ToWithFade(AppRoutes.orders);
                            },
                          ),
                          AccountTile(
                            icon: AppIconName.language,
                            title: context.tr('language'),
                            value: languageLabel,
                            onTap:
                                () => _toggleLanguage(
                                  context,
                                  state.locale.languageCode,
                                ),
                          ),
                          AccountTile(
                            icon: AppIconName.theme,
                            title: context.tr('theme'),
                            subtitle: themeLabel,
                            showArrow: false,
                            trailing: AccountSwitch(
                              value: state.isDarkMode,
                              onChanged:
                                  (value) => context
                                      .read<AppSettingsCubit>()
                                      .toggleTheme(value),
                            ),
                            onTap:
                                () => context
                                    .read<AppSettingsCubit>()
                                    .toggleTheme(!state.isDarkMode),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Reveal(
                      index: 2,
                      child: AccountSection(
                        title: context.tr('terms_of_use'),
                        children: [
                          AccountTile(
                            icon: AppIconName.privacy,
                            title: context.tr('privacy_policy'),
                            onTap: () => ToWithFade(AppRoutes.privacyPolicy),
                          ),
                          AccountTile(
                            icon: AppIconName.legal,
                            title: context.tr('terms_of_use'),
                            onTap: () => ToWithFade(AppRoutes.termsOfUse),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Reveal(
                      index: 3,
                      child: AccountSection(
                        title: context.tr('contact_us'),
                        children: [
                          AccountTile(
                            icon: AppIconName.info,
                            title: context.tr('about_us'),
                            onTap: () => ToWithFade(AppRoutes.aboutUs),
                          ),
                          AccountTile(
                            icon: AppIconName.support,
                            title: context.tr('contact_us'),
                            onTap: () => ToWithFade(AppRoutes.contactUs),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleLanguage(
    BuildContext context,
    String currentLanguageCode,
  ) async {
    final nextLocale =
        currentLanguageCode == 'ar' ? AppLocales.en : AppLocales.ar;
    await context.read<AppSettingsCubit>().setLocale(nextLocale);
    if (!context.mounted) return;
    context.setLocale(nextLocale);
  }
}
