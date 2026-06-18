import 'dart:convert';
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/dashboard/models/user_notification_model.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class UserNotificationController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();

  final RxList<UserNotificationModel> notifications =
      <UserNotificationModel>[].obs;

  bool get hasUnreadNotifications => notifications.any((n) => !n.isRead);

  final RxBool isLoading = false.obs;
  final RxBool showAllHistory = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  void toggleShowAllHistory() {
    showAllHistory.value = !showAllHistory.value;
  }

  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      final token = StorageService.token;
      final tokenType = StorageService.tokenType ?? 'Bearer';

      debugPrint('━━━━ FETCHING NOTIFICATIONS ━━━━');
      debugPrint('URL: ${ApiEndpoints.userNotificationList}');
      debugPrint(
          'Token: ${token != null ? "${token.substring(0, 10)}..." : "null"}');
      debugPrint('Token Type: $tokenType');

      final response = await _networkCaller.getRequest(
        ApiEndpoints.userNotificationList,
        token: '$tokenType $token',
      );

      debugPrint('Status Code: ${response.statusCode}');

      if (response.isSuccess) {
        final data = response.responseData;
        debugPrint('Response Data: ${jsonEncode(data)}');

        if (data != null && data['success'] == true) {
          final List list = data['data'] ?? [];
          notifications.assignAll(
            list.map((json) => UserNotificationModel.fromJson(json)).toList(),
          );
          debugPrint('Notifications assigned: ${notifications.length}');
        } else {
          debugPrint('API success was false or data was null');
        }
      } else {
        debugPrint('Error: ${response.errorMessage}');
        debugPrint('Full Response Data: ${response.responseData}');
      }
    } catch (e, stack) {
      debugPrint('Exception in fetchNotifications: $e');
      debugPrint('Stacktrace: $stack');
    } finally {
      isLoading.value = false;
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final token = StorageService.token;
      final tokenType = StorageService.tokenType ?? 'Bearer';

      final response = await _networkCaller.getRequest(
        ApiEndpoints.allNotificationMarkAsRead,
        token: '$tokenType $token',
      );

      if (response.isSuccess) {
        await fetchNotifications();
      } else {
        debugPrint('Failed to mark all as read: ${response.errorMessage}');
      }
    } catch (e) {
      debugPrint('Exception in markAllAsRead: $e');
    }
  }

  Future<void> markSingleAsRead(String notificationId) async {
    try {
      final token = StorageService.token;
      final tokenType = StorageService.tokenType ?? 'Bearer';

      final response = await _networkCaller.postRequest(
        ApiEndpoints.markSingleNotificationAsRead,
        token: '$tokenType $token',
        body: {'notification_id': notificationId},
      );

      if (response.isSuccess) {
        await fetchNotifications();
      } else {
        debugPrint(
            'Failed to mark notification as read: ${response.errorMessage}');
      }
    } catch (e) {
      debugPrint('Exception in markSingleAsRead: $e');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      final token = StorageService.token;
      final tokenType = StorageService.tokenType ?? 'Bearer';

      final response = await _networkCaller.postRequest(
        ApiEndpoints.deleteNotification,
        token: '$tokenType $token',
        body: {'notification_id': notificationId},
      );

      if (response.isSuccess) {
        await fetchNotifications();
      } else {
        debugPrint('Failed to delete notification: ${response.errorMessage}');
      }
    } catch (e) {
      debugPrint('Exception in deleteNotification: $e');
    }
  }

  Future<void> deleteAllNotifications() async {
    try {
      final token = StorageService.token;
      final tokenType = StorageService.tokenType ?? 'Bearer';

      debugPrint('━━━━ DELETE ALL NOTIFICATIONS ━━━━');
      debugPrint('URL: ${ApiEndpoints.deleteAllNotifications}');
      debugPrint(
        'Token: ${token != null ? "${token.substring(0, 10)}..." : "null"}',
      );
      debugPrint('Token Type: $tokenType');

      final response = await _networkCaller.postRequest(
        ApiEndpoints.deleteAllNotifications,
        token: '$tokenType $token',
      );
      final data = response.responseData;

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${jsonEncode(data)}');

      if (response.isSuccess && data is Map && data['success'] == true) {
        notifications.clear();
        showAllHistory.value = false;
        debugPrint(
          'All notifications deleted successfully: ${data['message']}',
        );
      } else {
        debugPrint(
          'Failed to delete all notifications: ${response.errorMessage}',
        );
      }
    } catch (e, stack) {
      debugPrint('Exception in deleteAllNotifications: $e');
      debugPrint('Stacktrace: $stack');
    } finally {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }
  }
}
