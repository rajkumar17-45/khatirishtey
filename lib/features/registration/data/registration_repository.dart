import '../../../core/services/api_client.dart';

abstract class RegistrationRepository {
  Future<Map<String, dynamic>> createProfile(Map<String, dynamic> profile);
  Future<Map<String, dynamic>> createPayment({
    required int amount,
    required String currency,
  });
}

class ApiRegistrationRepository implements RegistrationRepository {
  ApiRegistrationRepository(this.api);
  final ApiClient api;

  @override
  Future<Map<String, dynamic>> createProfile(
    Map<String, dynamic> profile,
  ) async {
    final response = await api.post('/registrations', data: profile);
    return Map<String, dynamic>.from(response.data as Map);
  }

  @override
  Future<Map<String, dynamic>> createPayment({
    required int amount,
    required String currency,
  }) async {
    final response = await api.post(
      '/payments',
      data: {'amount': amount, 'currency': currency},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}

class StaticRegistrationRepository implements RegistrationRepository {
  const StaticRegistrationRepository();
  @override
  Future<Map<String, dynamic>> createProfile(
    Map<String, dynamic> profile,
  ) async {
    final category = (profile['category'] ?? 'E').toString().toUpperCase();
    final sequence = DateTime.now().millisecondsSinceEpoch.toString().substring(
      7,
    );
    return {
      'id': 'static-profile',
      'registrationCode': '$category-$sequence',
      'membershipEnd': DateTime.now()
          .add(const Duration(days: 365))
          .toIso8601String(),
    };
  }

  @override
  Future<Map<String, dynamic>> createPayment({
    required int amount,
    required String currency,
  }) async => {'id': 'static-payment', 'status': 'paid'};
}
