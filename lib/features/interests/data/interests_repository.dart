import '../../../core/services/api_client.dart';
import '../../static_data/data/static_data_store.dart';

abstract class InterestsRepository {
  bool get isAvailable;
  Future<List<Map<String, dynamic>>> getInterests();
  Future<Map<String, dynamic>> sendInterest(String receiverId);
  Future<Map<String, dynamic>> respond(String interestId, String status);
}

class ApiInterestsRepository implements InterestsRepository {
  ApiInterestsRepository(this.api);
  final ApiClient api;

  @override
  bool get isAvailable => api.isConfigured;

  @override
  Future<List<Map<String, dynamic>>> getInterests() async {
    final response = await api.get('/interests');
    return (response.data as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  @override
  Future<Map<String, dynamic>> sendInterest(String receiverId) async {
    final response = await api.post(
      '/interests',
      data: {'receiverId': receiverId},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  @override
  Future<Map<String, dynamic>> respond(String interestId, String status) async {
    final response = await api.patch(
      '/interests/$interestId/respond',
      data: {'status': status},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}

class StaticInterestsRepository implements InterestsRepository {
  const StaticInterestsRepository();
  @override
  bool get isAvailable => true;
  @override
  Future<List<Map<String, dynamic>>> getInterests() async =>
      StaticDataStore.instance.interests;
  @override
  Future<Map<String, dynamic>> sendInterest(String receiverId) async =>
      StaticDataStore.instance.sendInterest(
        receiverId,
        receiverName: receiverId,
      );
  @override
  Future<Map<String, dynamic>> respond(
    String interestId,
    String status,
  ) async => StaticDataStore.instance.respond(interestId, status);
}
