import '../../../core/services/api_client.dart';

abstract class NotificationsRepository {
  Future<List<Map<String, dynamic>>> getNotifications();
  Future<void> markRead(String id);
}

class ApiNotificationsRepository implements NotificationsRepository {
  ApiNotificationsRepository(this.api);
  final ApiClient api;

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
  Future<List<Map<String, dynamic>>> getNotifications() async => const [];
  @override
  Future<void> markRead(String id) async {}
}
