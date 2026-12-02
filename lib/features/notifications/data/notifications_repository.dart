import '../../../core/services/api_client.dart';
import '../../static_data/data/static_data_store.dart';

abstract class NotificationsRepository {
  bool get isAvailable;
  Future<List<Map<String, dynamic>>> getNotifications();
  Future<void> markRead(String id);
}

class ApiNotificationsRepository implements NotificationsRepository {
  ApiNotificationsRepository(this.api);
  final ApiClient api;

  @override
  bool get isAvailable => api.isConfigured;

  @override
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final response = await api.get('/notifications');
    return (response.data as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  @override
  Future<void> markRead(String id) async {
    await api.patch('/notifications/$id/read');
  }
}

class StaticNotificationsRepository implements NotificationsRepository {
  const StaticNotificationsRepository();
  @override
  bool get isAvailable => true;
  @override
  Future<List<Map<String, dynamic>>> getNotifications() async =>
      StaticDataStore.instance.notifications;
  @override
  Future<void> markRead(String id) async {
    StaticDataStore.instance.markNotificationRead(id);
  }
}
