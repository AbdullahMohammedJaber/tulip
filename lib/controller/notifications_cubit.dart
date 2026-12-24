import 'package:tulip/controller/notifications_state.dart';
import 'package:tulip/core/models/notification_model.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final HttpClient _httpClient;

  NotificationsCubit({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient(),
      super(const NotificationsState());

  Future<void> loadNotifications({int pageNumber = 1}) async {
    emit(
      state.copyWith(
        status: NotificationsStatus.loading,
        notifications: pageNumber == 1 ? const [] : state.notifications,
        pageNumber: pageNumber,
        loadingMore: pageNumber > 1,
      ),
    );

    final result = await _httpClient.request<NotificationPage>(
      path: ApiService.notifications,
      method: RequestMethode.GET.name,
      queryParameters: {'PageNumber': pageNumber},
      converter:
          (json) =>
              json is Map
                  ? NotificationPage.fromJson(Map<String, dynamic>.from(json))
                  : const NotificationPage(
                    items: [],
                    pageNumber: 1,
                    pageSize: 10,
                    totalPages: 0,
                    totalCount: 0,
                    hasPreviousPage: false,
                    hasNextPage: false,
                  ),
    );

    if (!result.isSuccess || result.data == null) {
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          loadingMore: false,
          errorMessage:
              result.message?.toString() ?? 'unable_to_load_notifications',
        ),
      );
      return;
    }

    final page = result.data!;
    emit(
      state.copyWith(
        status: NotificationsStatus.success,
        notifications:
            pageNumber == 1
                ? page.items
                : [...state.notifications, ...page.items],
        pageNumber: page.pageNumber,
        totalCount: page.totalCount,
        hasNextPage: page.hasNextPage,
        loadingMore: false,
      ),
    );
  }

  Future<void> loadNextPage() async {
    if (state.loadingMore || !state.hasNextPage) return;
    await loadNotifications(pageNumber: state.pageNumber + 1);
  }
}
