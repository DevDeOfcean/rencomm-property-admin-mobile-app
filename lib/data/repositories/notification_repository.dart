import 'package:dio/dio.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';

class NotificationData {
  final List<dynamic> notifications;
  final int unreadCount;

  const NotificationData({
    required this.notifications,
    required this.unreadCount,
  });
}

class NotificationRepository {
  // ignore: unused_field
  final ApiClient _apiClient;

  NotificationRepository(this._apiClient);

  Future<NotificationData> getNotifications() async {
    try {
      final response = await _apiClient.dio.get('/notifications');
      final data = response.data;
      if (data is! Map ||
          data['notifications'] is! List ||
          data['unreadCount'] is! num) {
        throw const ServerFailure(
            'Invalid response from notifications endpoint');
      }
      return NotificationData(
        notifications: List<dynamic>.from(data['notifications'] as List),
        unreadCount: (data['unreadCount'] as num).toInt(),
      );
    } on DioException catch (e) {
      final message =
          e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(message ??
          'Unable to connect to the server. Please ensure the backend is running and you are connected.');
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _apiClient.dio.put('/notifications/$id/read');
    } on DioException catch (e) {
      final message =
          e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(message ?? 'Failed to mark notification as read');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiClient.dio.put('/notifications/read-all');
    } on DioException catch (e) {
      final message =
          e.response?.data is Map ? e.response?.data['message'] : null;
      throw ServerFailure(
          message ?? 'Failed to mark all notifications as read');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
