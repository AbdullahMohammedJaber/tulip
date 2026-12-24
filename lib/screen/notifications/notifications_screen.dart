import 'dart:ui' as ui;

import 'package:tulip/controller/notifications_cubit.dart';
import 'package:tulip/controller/notifications_state.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/notification_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/entrance_fade.dart';
import 'package:tulip/screen/widget/app_bar_widget.dart';
import 'package:tulip/screen/widget/empty_state.dart';
import 'package:tulip/screen/widget/error_retry_state.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationsCubit>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBarWidget(search: false, canBack: true),
          Expanded(
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                if (state.status == NotificationsStatus.loading &&
                    state.notifications.isEmpty) {
                  return const ListTileShimmer();
                }

                if (state.status == NotificationsStatus.failure &&
                    state.notifications.isEmpty) {
                  return ErrorRetryState(
                    center: true,
                    message: context.tr(
                      state.errorMessage ?? 'unable_to_load_notifications',
                    ),
                    onRetry:
                        () =>
                            context
                                .read<NotificationsCubit>()
                                .loadNotifications(),
                  );
                }

                final notifications = state.notifications;
                return RefreshIndicator(
                  color: ColorManager.primaryColor,
                  onRefresh:
                      () =>
                          context
                              .read<NotificationsCubit>()
                              .loadNotifications(),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    itemCount:
                        notifications.isEmpty
                            ? 2
                            : notifications.length +
                                1 +
                                (state.hasNextPage || state.loadingMore
                                    ? 1
                                    : 0),
                    separatorBuilder:
                        (_, index) => SizedBox(height: index == 0 ? 16 : 10),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _NotificationsHeader(count: state.totalCount);
                      }

                      if (notifications.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 48),
                          child: EmptyState(
                            icon: AppIconName.notification,
                            message: context.tr('notifications_empty'),
                          ),
                        );
                      }

                      final notificationIndex = index - 1;
                      if (notificationIndex >= notifications.length) {
                        return _LoadMoreNotificationsButton(
                          loading: state.loadingMore,
                        );
                      }

                      return FadeSlideIn(
                        index: notificationIndex,
                        child: _NotificationTile(
                          notification: notifications[notificationIndex],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsHeader extends StatelessWidget {
  final int count;

  const _NotificationsHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.tr('notifications'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppDesign.strongText(context),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          context
              .tr('notifications_subtitle')
              .replaceFirst('{count}', count.toString()),
          style: TextStyle(fontSize: 14, color: AppDesign.mutedText(context)),
        ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final title = notification.localizedTitle(languageCode);
    final body = notification.localizedBody(languageCode);
    final unread = !notification.isRead;
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);

    return Semantics(
      container: true,
      label: unread ? '• $title' : title,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              unread
                  ? AppDesign.softSurface(context)
                  : AppDesign.surface(context),
          borderRadius: BorderRadius.circular(AppDesign.radiusLg),
          border: Border.fromBorderSide(AppDesign.softBorder(context)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppDesign.surfaceMuted(context),
                borderRadius: BorderRadius.circular(AppDesign.radiusMd),
              ),
              child: AppIcon(
                _notificationIcon(notification),
                color: strong,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.35,
                            fontWeight:
                                unread ? FontWeight.w800 : FontWeight.w600,
                            color: strong,
                          ),
                        ),
                      ),
                      if (unread)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 8,
                            top: 6,
                          ),
                          child: Container(
                            height: 8,
                            width: 8,
                            decoration: BoxDecoration(
                              color: ColorManager.primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 14, height: 1.45),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatCreatedAt(notification.createdAt),
                    textDirection: ui.TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 12,
                      color: muted,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _LoadMoreNotificationsButton extends StatelessWidget {
  final bool loading;

  const _LoadMoreNotificationsButton({required this.loading});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed:
            loading
                ? null
                : () => context.read<NotificationsCubit>().loadNextPage(),
        child:
            loading
                ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                : Text(context.tr('see_all')),
      ),
    );
  }
}

String _notificationText(NotificationModel notification) {
  return '${notification.titleEn} ${notification.titleAr} '
          '${notification.bodyEn} ${notification.bodyAr}'
      .toLowerCase();
}

AppIconName _notificationIcon(NotificationModel notification) {
  final text = _notificationText(notification);
  if (text.contains('order') || text.contains('طلب')) {
    return AppIconName.delivery;
  }
  if (text.contains('offer') || text.contains('sale') || text.contains('عرض')) {
    return AppIconName.cart;
  }
  return AppIconName.notification;
}

String _formatCreatedAt(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} $hour:$minute';
}
