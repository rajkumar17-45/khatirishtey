import 'package:flutter_test/flutter_test.dart';
import 'package:khatirishtey/core/business/matching_rules.dart';

void main() {
  test('unknown visibility status is excluded; explicit false is eligible', () {
    expect(MatchingRules.excludedIfUnknown(null), isTrue);
    expect(MatchingRules.excludedIfUnknown('unknown'), isTrue);
    expect(MatchingRules.excludedIfUnknown(true), isTrue);
    expect(MatchingRules.excludedIfUnknown(false), isFalse);
  });

  group('MatchingRules.eligibleCandidates', () {
    const profiles = [
      (id: 'self', hidden: false, relationshipCompleted: false),
      (id: 'blocked', hidden: false, relationshipCompleted: false),
      (id: 'hidden', hidden: true, relationshipCompleted: false),
      (id: 'finalized', hidden: false, relationshipCompleted: true),
      (id: 'eligible', hidden: false, relationshipCompleted: false),
      (id: 'eligible', hidden: false, relationshipCompleted: false),
      (id: '', hidden: false, relationshipCompleted: false),
    ];

    test(
      'excludes self, blocked, hidden, finalized, duplicate, and empty IDs',
      () {
        final result = MatchingRules.eligibleCandidates(
          candidates: profiles,
          selfProfileId: 'self',
          blockedProfileIds: const ['blocked'],
          profileId: (profile) => profile.id,
          isHidden: (profile) => profile.hidden,
          relationshipCompleted: (profile) => profile.relationshipCompleted,
        );

        expect(result, hasLength(1));
        expect(result.single.id, 'eligible');
      },
    );

    test('normalizes whitespace in IDs before exclusion and deduplication', () {
      final result = MatchingRules.eligibleCandidates(
        candidates: const [
          (id: ' profile-1 ', hidden: false, relationshipCompleted: false),
          (id: 'profile-1', hidden: false, relationshipCompleted: false),
        ],
        selfProfileId: 'self',
        blockedProfileIds: const [],
        profileId: (profile) => profile.id,
        isHidden: (profile) => profile.hidden,
        relationshipCompleted: (profile) => profile.relationshipCompleted,
      );

      expect(result, hasLength(1));
    });
  });
}
