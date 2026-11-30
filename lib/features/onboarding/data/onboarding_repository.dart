import '../../../core/services/api_client.dart';

abstract class OnboardingRepository {
  Future<void> acceptLegalNotice();
  Future<void> saveGotraSelection(List<String> gotras);
  Future<void> acceptTerms();
}

class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository(this.api);
  final ApiClient api;

  @override
  Future<void> acceptLegalNotice() async {
    await api.post('/onboarding/legal-acceptance');
  }

  @override
  Future<void> saveGotraSelection(List<String> gotras) async {
    await api.put('/profiles/me/gotras', data: {'gotras': gotras});
  }

  @override
  Future<void> acceptTerms() async {
    await api.post('/onboarding/terms-acceptance');
  }
}

class StaticOnboardingRepository implements OnboardingRepository {
  const StaticOnboardingRepository();
  @override
  Future<void> acceptLegalNotice() async {}
  @override
  Future<void> saveGotraSelection(List<String> gotras) async {}
  @override
  Future<void> acceptTerms() async {}
}
