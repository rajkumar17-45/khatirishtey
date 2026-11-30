import '../../../core/services/api_client.dart';

abstract class InterestsRepository {
  Future<List<Map<String, dynamic>>> getInterests();
  Future<Map<String, dynamic>> sendInterest(String receiverId);
  Future<Map<String, dynamic>> respond(String interestId, String status);
}

class ApiInterestsRepository implements InterestsRepository {
  ApiInterestsRepository(this.api);
  final ApiClient api;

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
  Future<List<Map<String, dynamic>>> getInterests() async => const [];
  @override
  Future<Map<String, dynamic>> sendInterest(String receiverId) async => {
    'id': 'static-interest',
    'status': 'pending',
  };
  @override
  Future<Map<String, dynamic>> respond(
    String interestId,
    String status,
  ) async => {'id': interestId, 'status': status};
}
