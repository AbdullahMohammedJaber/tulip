import 'package:tulip/core/models/notification_model.dart';
import 'package:equatable/equatable.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<NotificationModel> notifications;
  final int pageNumber;
  final int totalCount;
  final bool hasNextPage;
  final bool loadingMore;
  final String? errorMessage;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.notifications = const [],
    this.pageNumber = 1,
    this.totalCount = 0,
    this.hasNextPage = false,
    this.loadingMore = false,
    this.errorMessage,
  });

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationModel>? notifications,
    int? pageNumber,
    int? totalCount,
    bool? hasNextPage,
    bool? loadingMore,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      pageNumber: pageNumber ?? this.pageNumber,
      totalCount: totalCount ?? this.totalCount,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    notifications,
    pageNumber,
    totalCount,
    hasNextPage,
    loadingMore,
    errorMessage,
  ];
}
