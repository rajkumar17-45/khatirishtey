import 'package:flutter_test/flutter_test.dart';
import 'package:khatirishtey/core/business/gotra_verification.dart';
import 'package:khatirishtey/app/config/app_config.dart';
import 'package:khatirishtey/core/business/matching_rules.dart';
import 'package:khatirishtey/core/constants/family_categories.dart';
import 'package:khatirishtey/core/models/location_master_data.dart';
import 'package:khatirishtey/features/registration/domain/registration_controller.dart';

MatchingConfiguration matchingConfiguration({
  int ordinaryAge = 2,
  int remarriageAge = 2,
}) => MatchingConfiguration(
  requiredEqualFields: const {},
  allowedGenderPairs: const {'boy|girl'},
  maximumAgeDifferenceYears: ordinaryAge,
  remarriageMaximumAgeDifferenceYears: remarriageAge,
  ageDirectionByViewerGender: const {'boy': AgeDirection.any},
  remarriageAgeDirection: AgeDirection.any,
  remarriageActivation: RemarriageActivation.either,
  excludeSameVillage: false,
  requireLocationForMatch: false,
  requireGotraData: false,
  nearbyCitiesByCity: const {},
  prohibitedGotraPairs: const {},
);

void main() {
  test('demo Gotra mode works locally without real rules', () {
    const config = GotraVerificationConfiguration.demo();
    expect(config.isValid, isTrue);
    expect(
      config.verify(null, null),
      GotraVerificationResult.missingInformation,
    );
    expect(
      config.verify('Gahlot', 'Solanki'),
      GotraVerificationResult.approved,
    );
  });

  test('demo/static data is enabled by default for offline app use', () {
    expect(AppConfig.useStaticData, isTrue);
    expect(AppConfig.useOfflineRepositories, isTrue);
  });
  group('family category configuration', () {
    test('missing criteria remain unconfigured, with no fallback code', () {
      expect(FamilyCategories.unconfigured.criteriaFor('A'), isNull);
      expect(FamilyCategories.unconfigured.isConfigured, isFalse);
      expect(FamilyCategories.code('unknown'), isNull);
    });

    test('rejects unknown category and empty criterion values', () {
      expect(
        () => FamilyCategoryConfiguration.fromJson({
          'criteria': {'Z': 'example'},
        }),
        throwsFormatException,
      );
      expect(
        () => FamilyCategoryConfiguration.fromJson({
          'criteria': {'A': '  '},
        }),
        throwsFormatException,
      );
    });
  });

  group('Gotra configuration', () {
    test('missing rules never approve a Gotra pair', () {
      const config = GotraVerificationConfiguration(approvedPairs: null);
      expect(config.verify('one', 'two'), GotraVerificationResult.unconfigured);
    });

    test('only explicitly configured pairs are approved', () {
      const config = GotraVerificationConfiguration(
        approvedPairs: {'first|second'},
        firstInputLabel: 'source configured first field',
        secondInputLabel: 'source configured second field',
      );
      expect(
        config.verify(' first ', ' second '),
        GotraVerificationResult.approved,
      );
      expect(
        config.verify('first', 'first'),
        GotraVerificationResult.notApproved,
      );
      expect(
        config.verify(null, 'second'),
        GotraVerificationResult.missingInformation,
      );
    });

    test('rejects malformed configured pairs', () {
      expect(
        () => GotraVerificationConfiguration.fromJson({
          'approvedPairs': ['only-one-side'],
        }),
        throwsFormatException,
      );
      expect(
        () => GotraVerificationConfiguration.fromJson({
          'approvedPairs': <String>[],
          'firstInputLabel': 'configured input one',
          'secondInputLabel': 'configured input two',
        }),
        throwsFormatException,
      );
    });
  });

  group('age and matching configuration', () {
    test('registration age fails closed without an approved minimum', () {
      final adult = DateTime(
        DateTime.now().year - 30,
        DateTime.now().month,
        DateTime.now().day,
      );
      expect(MatchingRules.isRegistrationAgeValid(adult), isFalse);
      expect(
        MatchingRules.isRegistrationAgeValid(
          adult,
          configuration: const RegistrationAgeConfiguration(minimumAge: -1),
        ),
        isFalse,
      );
    });

    test('registration age honors configured boundary', () {
      final now = DateTime.now();
      final exact = DateTime(now.year - 18, now.month, now.day);
      final oneDayShort = DateTime(now.year - 18, now.month, now.day + 1);
      const config = RegistrationAgeConfiguration(minimumAge: 18);
      expect(
        MatchingRules.isRegistrationAgeValid(exact, configuration: config),
        isTrue,
      );
      expect(
        MatchingRules.isRegistrationAgeValid(
          oneDayShort,
          configuration: config,
        ),
        isFalse,
      );
    });

    test('matching fails closed with missing or invalid configuration', () {
      expect(matchingConfiguration(remarriageAge: -1).isValid, isFalse);
      expect(
        () => MatchingConfiguration.fromJson({'maximumAgeDifferenceYears': 3}),
        throwsFormatException,
      );
      expect(
        () => MatchingConfiguration.fromJson({
          'requiredEqualFields': [1],
          'allowedGenderPairs': [],
          'ageDirectionByViewerGender': {'boy': 'any'},
          'remarriageAgeDirection': 'any',
          'remarriageActivation': 'either',
          'maximumAgeDifferenceYears': 2,
          'remarriageMaximumAgeDifferenceYears': 2,
          'excludeSameVillage': false,
          'requireLocationForMatch': false,
          'requireGotraData': false,
          'nearbyCitiesByCity': {},
          'prohibitedGotraPairs': [],
        }),
        throwsFormatException,
      );
      expect(
        MatchingRules.profileMatches(
          configuration: null,
          gender: 'boy',
          birthDate: DateTime(1990),
          maritalStatus: 'remarriage',
          manglik: 'no',
          category: 'A',
          village: '',
          city: null,
          gotras: const [],
          candidateGender: 'girl',
          candidateBirthDate: DateTime(1990),
          candidateMaritalStatus: 'remarriage',
          candidateManglik: 'no',
          candidateCategory: 'A',
          candidateVillage: '',
          candidateCity: null,
          candidateGotras: const [],
          relationshipCompleted: false,
        ),
        isFalse,
      );
    });

    test('remarriage age boundary is supplied by configuration', () {
      final first = DateTime(DateTime.now().year - 40, 1, 1);
      final second = DateTime(DateTime.now().year - 42, 1, 1);
      bool matchesWithBoundary(int boundary) => MatchingRules.profileMatches(
        configuration: matchingConfiguration(remarriageAge: boundary),
        gender: 'boy',
        birthDate: first,
        maritalStatus: 'remarriage',
        manglik: 'no',
        category: 'A',
        village: '',
        city: null,
        gotras: const [],
        candidateGender: 'girl',
        candidateBirthDate: second,
        candidateMaritalStatus: 'remarriage',
        candidateManglik: 'no',
        candidateCategory: 'A',
        candidateVillage: '',
        candidateCity: null,
        candidateGotras: const [],
        relationshipCompleted: false,
      );

      expect(matchesWithBoundary(1), isFalse);
      expect(matchesWithBoundary(2), isTrue);
    });
  });

  group('location master data', () {
    test('empty master data exposes no defaults', () {
      expect(LocationMasterData.empty.isConfigured, isFalse);
      expect(LocationMasterData.empty.states, isEmpty);
    });

    test('rejects duplicate or incomplete location lists', () {
      expect(
        () => LocationMasterData.fromJson({
          'states': ['State', 'State'],
          'districtsByState': {
            'State': ['District'],
          },
          'tehsilsByDistrict': {
            'District': ['Tehsil'],
          },
          'citiesByDistrict': {
            'District': ['City'],
          },
          'villagesByCity': {
            'City': ['Village'],
          },
        }),
        throwsFormatException,
      );
      expect(() => LocationMasterData.fromJson({}), throwsFormatException);
    });
  });

  test('registration payload omits raw Aadhaar numbers', () {
    final controller = RegistrationController();
    final payload = controller.toJson();
    expect(
      payload.keys.where((key) => key.toLowerCase().contains('aadhaar')),
      isEmpty,
    );
    controller.dispose();
  });
}
