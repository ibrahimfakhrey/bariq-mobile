import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/notification_model.dart';

class NotificationsState {
  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? error;
  final int unreadCount;

  const NotificationsState({
    this.notifications = const [],
    this.isLoading = false,
    this.error,
    this.unreadCount = 0,
  });

  NotificationsState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? error,
    int? unreadCount,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  NotificationsNotifier() : super(const NotificationsState());

  Future<void> fetchNotifications() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient.instance.get(ApiEndpoints.notifications);

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        List<dynamic> items = [];

        if (data is Map) {
          items = data['notifications'] ?? data['items'] ?? [];
        } else if (data is List) {
          items = data;
        }

        final notifications = items.map((e) => NotificationModel.fromJson(e)).toList();
        final unread = notifications.where((n) => !n.isRead).length;

        state = state.copyWith(
          notifications: notifications,
          isLoading: false,
          unreadCount: unread,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'فشل في تحميل الإشعارات',
        );
      }
    } on DioException catch (e) {
      final error = ApiException.fromDioException(e);
      state = state.copyWith(
        isLoading: false,
        error: error.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'حدث خطأ غير متوقع',
      );
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.readNotification(id),
      );

      if (response.statusCode == 200) {
        final updated = state.notifications.map((n) {
          if (n.id == id) {
            return n.copyWith(isRead: true);
          }
          return n;
        }).toList();

        final unread = updated.where((n) => !n.isRead).length;
        state = state.copyWith(
          notifications: updated,
          unreadCount: unread,
        );
      }
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.readAllNotifications,
      );

      if (response.statusCode == 200) {
        final updated = state.notifications.map((n) {
          return n.copyWith(isRead: true);
        }).toList();

        state = state.copyWith(
          notifications: updated,
          unreadCount: 0,
        );
      }
    } catch (e) {
      // Silently fail
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier();
});
