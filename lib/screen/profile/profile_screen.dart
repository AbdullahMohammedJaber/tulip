import 'dart:ui' as ui;

import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/models/order_model.dart';
import 'package:tulip/core/models/user_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_dialog.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:tulip/controller/orders_cubit.dart';
import 'package:tulip/controller/orders_state.dart';
import 'package:tulip/controller/profile_cubit.dart';
import 'package:tulip/controller/profile_state.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/account/account_components.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/screen/widget/order_status_badge.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _ProfileSection { information, orders }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  _ProfileSection _selectedSection = _ProfileSection.information;

  @override
  void initState() {
    super.initState();
    if (AppStorage.isLogin) {
      context.read<ProfileCubit>().loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AccountHeaderShell(
            title: context.tr('profile'),
            subtitle:
                AppStorage.isLogin
                    ? context.tr('profile_information')
                    : context.tr('guest_profile_message'),
          ),
          Expanded(
            child:
                AppStorage.isLogin
                    ? BlocBuilder<ProfileCubit, ProfileState>(
                      builder: (context, state) {
                        if (state.status == ProfileStatus.failure) {
                          return ErrorRetryState(
                            center: true,
                            message: context.tr(
                              state.errorMessage ?? 'unable_to_load_profile',
                            ),
                            onRetry:
                                () =>
                                    context.read<ProfileCubit>().loadProfile(),
                          );
                        }
                        if (state.status == ProfileStatus.loading ||
                            state.user == null) {
                          return const _ProfileShimmer();
                        }

                        final user = state.user!;
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                          children: [
                            Reveal(child: _ProfileHero(user: user)),
                            const SizedBox(height: AppDesign.space20),
                            _SectionSwitcher(
                              selected: _selectedSection,
                              onSelect:
                                  (section) => setState(
                                    () => _selectedSection = section,
                                  ),
                            ),
                            const SizedBox(height: AppDesign.space16),
                            AnimatedSwitcher(
                              duration: AppDesign.motion(
                                context,
                                AppDesign.normal,
                              ),
                              child:
                                  _selectedSection ==
                                          _ProfileSection.information
                                      ? _ProfileInformation(
                                        key: const ValueKey(
                                          'profile-information',
                                        ),
                                        user: user,
                                      )
                                      : const _OrderHistory(
                                        key: ValueKey('profile-orders'),
                                      ),
                            ),
                            const SizedBox(height: AppDesign.space24),
                            AccountSection(
                              children: [
                                AccountTile(
                                  icon: AppIconName.logout,
                                  title: context.tr('logout'),
                                  loading: state.isLoggingOut,
                                  showArrow: false,
                                  onTap:
                                      state.isDeletingAccount
                                          ? null
                                          : _confirmLogout,
                                ),
                                AccountTile(
                                  icon: AppIconName.delete,
                                  title: context.tr('delete_account'),
                                  danger: true,
                                  loading: state.isDeletingAccount,
                                  showArrow: false,
                                  onTap:
                                      state.isLoggingOut
                                          ? null
                                          : _confirmDeleteAccount,
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    )
                    : const _GuestProfile(),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await _showProfileActionDialog(
      context: context,
      titleKey: 'logout_confirm_title',
      messageKey: 'logout_confirm_message',
      confirmKey: 'logout',
      danger: false,
      icon: AppIconName.logout,
    );

    if (confirmed != true || !mounted) return;

    final completed = await context.read<ProfileCubit>().logout();
    if (completed && mounted) {
      ToRemoveAll(AppRoutes.login);
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await _showProfileActionDialog(
      context: context,
      titleKey: 'delete_account_confirm_title',
      messageKey: 'delete_account_confirm_message',
      confirmKey: 'delete_account',
      danger: true,
      icon: AppIconName.delete,
    );

    if (confirmed != true || !mounted) return;

    final completed = await context.read<ProfileCubit>().deleteAccount();
    if (completed && mounted) {
      ToRemoveAll(AppRoutes.login);
    }
  }
}

class _SectionSwitcher extends StatelessWidget {
  final _ProfileSection selected;
  final ValueChanged<_ProfileSection> onSelect;

  const _SectionSwitcher({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<_ProfileSection>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, 48),
          backgroundColor: AppDesign.surface(context),
          foregroundColor: AppDesign.mutedText(context),
          selectedBackgroundColor: ColorManager.primaryStrong,
          selectedForegroundColor: ColorManager.onPrimary,
          side: BorderSide.none,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDesign.radiusMd),
          ),
        ),
        segments: [
          ButtonSegment(
            value: _ProfileSection.information,
            label: Text(context.tr('personal_information')),
          ),
          ButtonSegment(
            value: _ProfileSection.orders,
            label: Text(context.tr('orders')),
          ),
        ],
        selected: {selected},
        onSelectionChanged: (value) => onSelect(value.first),
      ),
    );
  }
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDesign.space24),
        decoration: AppDesign.cardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppDesign.softSurface(context),
                borderRadius: BorderRadius.circular(AppDesign.radiusLg),
              ),
              child: AppIcon(
                AppIconName.profile,
                size: 24,
                color: AppDesign.accentText(context),
              ),
            ),
            const SizedBox(height: AppDesign.space16),
            Text(
              context.tr('profile'),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppDesign.strongText(context),
              ),
            ),
            const SizedBox(height: AppDesign.space8),
            Text(
              context.tr('guest_profile_message'),
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppDesign.mutedText(context),
              ),
            ),
            const SizedBox(height: AppDesign.space24),
            ButtonWidget(
              title: context.tr('login'),
              onTap: () => ToWithFade(AppRoutes.login),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  final UserModel user;

  const _ProfileHero({required this.user});

  @override
  Widget build(BuildContext context) {
    final phone = user.phone.trim();
    final muted = AppDesign.mutedText(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDesign.space16),
      decoration: AppDesign.cardDecoration(context),
      child: Row(
        children: [
          AccountAvatar(name: user.name, size: 64),
          const SizedBox(width: AppDesign.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: AppDesign.strongText(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 14),
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    phone,
                    maxLines: 1,
                    textDirection: ui.TextDirection.ltr,
                    style: TextStyle(color: muted, fontSize: 14),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInlineField extends StatelessWidget {
  final String label;
  final String value;
  final AppIconName icon;

  const _ProfileInlineField({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppDesign.surfaceMuted(context),
                borderRadius: BorderRadius.circular(AppDesign.radiusMd),
              ),
              child: AppIcon(
                icon,
                size: 20,
                color: AppDesign.strongText(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppDesign.mutedText(context),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppDesign.strongText(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool?> _showProfileActionDialog({
  required BuildContext context,
  required String titleKey,
  required String messageKey,
  required String confirmKey,
  required bool danger,
  AppIconName? icon,
}) {
  return showAppConfirmDialog(
    context,
    title: context.tr(titleKey),
    message: context.tr(messageKey),
    confirmText: context.tr(confirmKey),
    cancelText: context.tr('cancel'),
    destructive: danger,
    svgIcon: icon,
  );
}

class _ProfileInformation extends StatelessWidget {
  final UserModel user;

  const _ProfileInformation({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final rows = [
      _ProfileInlineField(
        label: context.tr('user_name'),
        value: user.name,
        icon: AppIconName.personalInfo,
      ),
      _ProfileInlineField(
        label: context.tr('email_address'),
        value: user.email,
        icon: AppIconName.sms,
      ),
      _ProfileInlineField(
        label: context.tr('phone_number'),
        icon: AppIconName.phone,
        value: user.phone.trim().isEmpty ? '-' : user.phone,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: AppDesign.cardDecoration(context),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: AppDesign.borderColor(context),
              ),
          ],
        ],
      ),
    );
  }
}

class _OrderHistory extends StatefulWidget {
  const _OrderHistory({super.key});

  @override
  State<_OrderHistory> createState() => _OrderHistoryState();
}

class _OrderHistoryState extends State<_OrderHistory> {
  @override
  void initState() {
    super.initState();
    final ordersCubit = context.read<OrdersCubit>();
    if (ordersCubit.state.status == OrdersStatus.initial) {
      ordersCubit.loadMyOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final Widget body;
        if (state.status == OrdersStatus.loading && state.orders.isEmpty) {
          body = Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  const ShimmerBox(width: double.infinity, height: 48),
                  if (i < 2) const SizedBox(height: 12),
                ],
              ],
            ),
          );
        } else if (state.status == OrdersStatus.failure &&
            state.orders.isEmpty) {
          body = Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: ErrorRetryState(
              message: context.tr(
                state.errorMessage ?? 'unable_to_load_orders',
              ),
              onRetry: () => context.read<OrdersCubit>().loadMyOrders(),
            ),
          );
        } else if (state.orders.isEmpty) {
          body = Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: Column(
              children: [
                AppIcon(
                  AppIconName.order,
                  size: 32,
                  color: AppDesign.mutedText(context),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('orders_empty'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppDesign.mutedText(context),
                  ),
                ),
              ],
            ),
          );
        } else {
          body = Column(
            children: [
              for (var i = 0; i < state.orders.length; i++) ...[
                _OrderHistoryTile(order: state.orders[i]),
                if (i < state.orders.length - 1)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: AppDesign.borderColor(context),
                  ),
              ],
            ],
          );
        }

        return Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: AppDesign.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  context.tr('order_history'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppDesign.strongText(context),
                  ),
                ),
              ),
              body,
            ],
          ),
        );
      },
    );
  }
}

class _OrderHistoryTile extends StatelessWidget {
  final OrderModel order;

  const _OrderHistoryTile({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('order_id')} #${order.id}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppDesign.strongText(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatOrderDate(order.createdAt),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppDesign.mutedText(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OrderStatusBadge(status: order.status, statusKey: order.statusKey),
        ],
      ),
    );
  }
}

String _formatOrderDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

class _ProfileShimmer extends StatelessWidget {
  const _ProfileShimmer();

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDesign.radiusLg);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ShimmerBox(width: double.infinity, height: 96, borderRadius: radius),
          const SizedBox(height: 20),
          ShimmerBox(width: double.infinity, height: 48, borderRadius: radius),
          const SizedBox(height: 16),
          ShimmerBox(width: double.infinity, height: 200, borderRadius: radius),
        ],
      ),
    );
  }
}
