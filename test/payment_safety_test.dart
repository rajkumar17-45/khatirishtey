import 'package:flutter_test/flutter_test.dart';
import 'package:khatirishtey/app/config/app_config.dart';
import 'package:khatirishtey/core/services/api_client.dart';
import 'package:khatirishtey/core/services/api_exception.dart';
import 'package:khatirishtey/features/registration/data/registration_repository.dart';

void main() {
  test('payment remains disabled until an approved gateway is configured', () {
    expect(AppConfig.paymentIntegrationAvailable, isFalse);
  });

  test('static registration repository never reports a paid payment', () async {
    const repository = StaticRegistrationRepository();

    await expectLater(
      repository.createPayment(amount: 100, currency: 'INR'),
      throwsA(isA<ApiException>()),
    );
  });

  test(
    'API client fails clearly when no backend URL is configured',
    () {
      expect(() => ApiClient().get('/profiles'), throwsA(isA<ApiException>()));
    },
    skip: AppConfig.apiBaseUrl.isNotEmpty,
  );
}
