import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:khatirishtey/core/models/location_master_data.dart';
import 'package:khatirishtey/core/services/api_exception.dart';
import 'package:khatirishtey/features/discovery/data/profile_repository.dart';
import 'package:khatirishtey/features/auth/data/auth_repository.dart';
import 'package:khatirishtey/features/interests/data/interests_repository.dart';
import 'package:khatirishtey/features/notifications/data/notifications_repository.dart';
import 'package:khatirishtey/features/onboarding/data/onboarding_repository.dart';
import 'package:khatirishtey/features/profile/data/profile_repository.dart';
import 'package:khatirishtey/features/registration/data/registration_repository.dart';
import 'package:khatirishtey/features/registration/domain/registration_controller.dart';
import 'package:khatirishtey/features/static_data/data/static_data_store.dart';

void main() {
  testWidgets(
    'registration review remains navigable without location master data',
    (tester) async {
      final controller = RegistrationController(
        locationMasterData: LocationMasterData.empty,
      )..step = 1;
      await tester.pumpWidget(_registrationControllerHarness(controller));

      expect(controller.validateCurrentStep(), isTrue);
      expect(controller.state, isNull);
      expect(controller.district, isNull);
      expect(controller.tehsil, isNull);
      controller.dispose();
    },
  );

  testWidgets(
    'offline demo permits registration while unconfigured production age blocks',
    (tester) async {
      final controller = RegistrationController(allowOfflineDemo: true)
        ..step = 2
        ..maritalStatus = 'engagement'
        ..birthDate = DateTime(2025, 1, 1)
        ..birthTime = const TimeOfDay(hour: 12, minute: 0);
      await tester.pumpWidget(_registrationControllerHarness(controller));

      expect(controller.validateCurrentStep(), isTrue);
      expect(controller.isAdult, isTrue);
      controller.dispose();
    },
  );

  group('static mode remains separate from production services', () {
    test(
      'static auth accepts only its clearly scoped development OTP',
      () async {
        const repository = StaticAuthRepository();
        expect(repository.isStaticDataMode, isTrue);
        expect(repository.developmentOtp, '123456');
        await repository.sendOtp('1234567890');
        await repository.verifyOtp('1234567890', '123456');
        await expectLater(
          repository.verifyOtp('1234567890', '000000'),
          throwsA(isA<ApiException>()),
        );
        await expectLater(
          repository.sendOtp('123'),
          throwsA(isA<ApiException>()),
        );
        await repository.logout();
      },
    );

    test('static onboarding persists consent for the local session', () async {
      StaticDataStore.instance.reset();
      const repository = StaticOnboardingRepository();
      await repository.acceptLegalNotice();
      await repository.saveGotraSelection(const ['one', 'two']);
      await repository.acceptTerms();
      expect(StaticDataStore.instance.legalNoticeAccepted, isTrue);
      expect(StaticDataStore.instance.selectedGotras, ['one', 'two']);
      expect(StaticDataStore.instance.termsAccepted, isTrue);
      await expectLater(
        repository.saveGotraSelection(const ['', 'two']),
        throwsA(isA<ApiException>()),
      );
    });

    test('static registration never creates a synthetic profile', () async {
      const repository = StaticRegistrationRepository();
      await expectLater(
        repository.createProfile(const {'name': 'Applicant'}),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        repository.createPayment(amount: 100, currency: 'INR'),
        throwsA(isA<ApiException>()),
      );
    });

    test(
      'static interests are shared with discovery for this session',
      () async {
        StaticDataStore.instance.reset();
        const interests = StaticInterestsRepository();
        expect(interests.isAvailable, isTrue);
        final incoming = await interests.getInterests();
        expect(incoming, hasLength(1));
        expect(incoming.single['direction'], 'received');
        final accepted = await interests.respond(
          incoming.single['id'] as String,
          'accepted',
        );
        expect(accepted['status'], 'accepted');
        const matches = StaticMatchRepository();
        await matches.sendInterest('C-48291');
        final requests = await interests.getInterests();
        expect(requests, hasLength(2));
        final sent = requests.firstWhere((item) => item['direction'] == 'sent');
        expect(sent['profileName'], 'Priya Sharma');
        await expectLater(
          matches.sendInterest('C-48291'),
          throwsA(isA<ApiException>()),
        );
        await expectLater(
          interests.respond(sent['id'] as String, 'accepted'),
          throwsA(isA<ApiException>()),
        );
      },
    );

    test(
      'static notifications show a real empty state and reject unknown IDs',
      () async {
        StaticDataStore.instance.reset();
        const notifications = StaticNotificationsRepository();
        expect(notifications.isAvailable, isTrue);
        expect(await notifications.getNotifications(), isEmpty);
        await expectLater(
          notifications.markRead('notification-id'),
          throwsA(isA<ApiException>()),
        );
      },
    );

    test(
      'static profile edits, visibility and blocklist persist locally',
      () async {
        StaticProfileRepository.resetForTest();
        const repository = StaticProfileRepository();
        await repository.updateProfile({'name': 'Edited in this session'});
        expect((await repository.getProfile()).name, 'Edited in this session');
        await repository.setProfileHidden(true);
        expect((await repository.getProfile()).hidden, isTrue);
        await repository.updateBlocklist(['candidate-id']);
        expect(await repository.getBlocklist(), ['candidate-id']);
        await repository.completeRelationship(true);
        expect((await repository.getProfile()).relationshipCompleted, isTrue);
        StaticProfileRepository.resetForTest();
      },
    );
  });
}

Widget _registrationControllerHarness(RegistrationController controller) =>
    ChangeNotifierProvider<RegistrationController>.value(
      value: controller,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Form(
            key: context.read<RegistrationController>().formKey,
            child: const SizedBox(),
          ),
        ),
      ),
    );
