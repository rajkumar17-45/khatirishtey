import '../../../core/services/api_client.dart';

abstract class AuthRepository {
  Future<void> sendOtp(String mobile);
  Future<void> verifyOtp(String mobile, String otp);
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this.api);
  final ApiClient api;

  @override
  Future<void> sendOtp(String mobile) async {
    await api.post('/auth/otp/send', data: {'mobile': mobile});
  }

  @override
  Future<void> verifyOtp(String mobile, String otp) async {
    await api.post('/auth/otp/verify', data: {'mobile': mobile, 'otp': otp});
  }

  @override
  Future<void> logout() async => api.post('/auth/logout');
}

class StaticAuthRepository implements AuthRepository {
  const StaticAuthRepository();
  @override
  Future<void> sendOtp(String mobile) async {}
  @override
  Future<void> verifyOtp(String mobile, String otp) async {}
  @override
  Future<void> logout() async {}
}
