import '../../../core/services/api_client.dart';
import '../../../core/services/api_exception.dart';

abstract class AuthRepository {
  bool get isStaticDataMode;
  String? get developmentOtp;
  Future<void> sendOtp(String mobile);
  Future<void> verifyOtp(String mobile, String otp);
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this.api);
  final ApiClient api;

  @override
  bool get isStaticDataMode => false;

  @override
  String? get developmentOtp => null;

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

  static const _otp = '123456';

  @override
  bool get isStaticDataMode => true;

  @override
  String get developmentOtp => _otp;

  @override
  Future<void> sendOtp(String mobile) async {
    if (!RegExp(r'^\d{10}$').hasMatch(mobile)) {
      throw const ApiException('Enter a valid 10-digit mobile number.');
    }
  }

  @override
  Future<void> verifyOtp(String mobile, String otp) async {
    if (!RegExp(r'^\d{10}$').hasMatch(mobile) || otp.trim() != _otp) {
      throw const ApiException('Invalid development OTP.');
    }
  }

  @override
  Future<void> logout() async {}
}
