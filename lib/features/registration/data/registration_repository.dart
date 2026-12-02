import '../../../core/services/api_client.dart';
import '../../../core/services/api_exception.dart';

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
  ) async => throw const ApiException(
    'Registration service is unavailable in static-data mode.',
  );

  @override
  Future<Map<String, dynamic>> createPayment({
    required int amount,
    required String currency,
  }) async {
    throw const ApiException(
      'Payment integration is unavailable in static-data mode.',
    );
  }
}
