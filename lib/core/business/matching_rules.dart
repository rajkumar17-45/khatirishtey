enum AgeDirection { candidateYoungerOrEqual, candidateOlderOrEqual, any }

enum RemarriageActivation { viewerOnly, candidateOnly, either, both }

class MatchingConfiguration {
  const MatchingConfiguration({
    required this.requiredEqualFields,
    required this.allowedGenderPairs,
    required this.maximumAgeDifferenceYears,
    required this.remarriageMaximumAgeDifferenceYears,
    required this.ageDirectionByViewerGender,
    required this.remarriageAgeDirection,
    required this.remarriageActivation,
    required this.excludeSameVillage,
    required this.requireLocationForMatch,
    required this.requireGotraData,
    required this.nearbyCitiesByCity,
    required this.prohibitedGotraPairs,
  });

  /// Null means a required rule has not been configured.
  final Set<String>? requiredEqualFields;
  final Set<String>? allowedGenderPairs;
  final int? maximumAgeDifferenceYears;
  final int? remarriageMaximumAgeDifferenceYears;
  final Map<String, AgeDirection>? ageDirectionByViewerGender;
  final AgeDirection? remarriageAgeDirection;
  final RemarriageActivation? remarriageActivation;
  final bool? excludeSameVillage;
  final bool? requireLocationForMatch;
  final bool? requireGotraData;
  final Map<String, Set<String>>? nearbyCitiesByCity;
  final Set<String>? prohibitedGotraPairs;

  bool get isValid {
    const supportedFields = {'category', 'maritalStatus', 'manglik'};
    if (requiredEqualFields == null ||
        !supportedFields.containsAll(requiredEqualFields!) ||
        allowedGenderPairs == null ||
        maximumAgeDifferenceYears == null ||
        maximumAgeDifferenceYears! < 0 ||
        remarriageMaximumAgeDifferenceYears == null ||
        remarriageMaximumAgeDifferenceYears! < 0 ||
        ageDirectionByViewerGender == null ||
        ageDirectionByViewerGender!.isEmpty ||
        remarriageAgeDirection == null ||
        remarriageActivation == null ||
        excludeSameVillage == null ||
        requireLocationForMatch == null ||
        requireGotraData == null ||
        nearbyCitiesByCity == null ||
        prohibitedGotraPairs == null) {
      return false;
    }
    if (allowedGenderPairs!.any((pair) => !_isPair(pair)) ||
        prohibitedGotraPairs!.any((pair) => !_isPair(pair))) {
      return false;
    }
    return true;
  }

  static bool _isPair(String value) {
    final parts = value.split('|');
    return parts.length == 2 && parts.every((part) => part.trim().isNotEmpty);
  }

  factory MatchingConfiguration.fromJson(Map<String, dynamic> json) {
    final equalFields = json['requiredEqualFields'];
    final genderPairs = json['allowedGenderPairs'];
    final directions = json['ageDirectionByViewerGender'];
    final nearby = json['nearbyCitiesByCity'];
    final gotraPairs = json['prohibitedGotraPairs'];
    final maxAge = json['maximumAgeDifferenceYears'];
    final maxRemarriageAge = json['remarriageMaximumAgeDifferenceYears'];
    final excludeVillage = json['excludeSameVillage'];
    final requireLocation = json['requireLocationForMatch'];
    final requireGotra = json['requireGotraData'];
    final remarriageDirectionRaw = json['remarriageAgeDirection'];
    final remarriageActivationRaw = json['remarriageActivation'];
    if (equalFields is! List ||
        equalFields.any((value) => value is! String) ||
        genderPairs is! List ||
        genderPairs.any((value) => value is! String) ||
        directions is! Map ||
        directions.keys.any((key) => key is! String) ||
        nearby is! Map ||
        nearby.keys.any((key) => key is! String) ||
        gotraPairs is! List ||
        gotraPairs.any((value) => value is! String) ||
        maxAge is! int ||
        maxRemarriageAge is! int ||
        excludeVillage is! bool ||
        requireLocation is! bool ||
        requireGotra is! bool) {
      throw const FormatException('Matching configuration is incomplete.');
    }
    final remarriageDirection = switch (remarriageDirectionRaw) {
      'candidateYoungerOrEqual' => AgeDirection.candidateYoungerOrEqual,
      'candidateOlderOrEqual' => AgeDirection.candidateOlderOrEqual,
      'any' => AgeDirection.any,
      _ => throw const FormatException('Invalid remarriage age direction.'),
    };
    final remarriageActivation = switch (remarriageActivationRaw) {
      'viewerOnly' => RemarriageActivation.viewerOnly,
      'candidateOnly' => RemarriageActivation.candidateOnly,
      'either' => RemarriageActivation.either,
      'both' => RemarriageActivation.both,
      _ => throw const FormatException('Invalid remarriage activation.'),
    };
    final parsedDirections = <String, AgeDirection>{};
    for (final entry in directions.entries) {
      final value = switch (entry.value) {
        'candidateYoungerOrEqual' => AgeDirection.candidateYoungerOrEqual,
        'candidateOlderOrEqual' => AgeDirection.candidateOlderOrEqual,
        'any' => AgeDirection.any,
        _ => throw const FormatException('Invalid configured age direction.'),
      };
      parsedDirections[entry.key.toString()] = value;
    }
    final parsedNearby = <String, Set<String>>{};
    for (final entry in nearby.entries) {
      if (entry.value is! List ||
          (entry.value as List).any((city) => city is! String)) {
        throw const FormatException('Invalid nearby-city configuration.');
      }
      parsedNearby[entry.key.toString()] = (entry.value as List)
          .cast<String>()
          .toSet();
    }
    final result = MatchingConfiguration(
      requiredEqualFields: equalFields.cast<String>().toSet(),
      allowedGenderPairs: genderPairs.cast<String>().toSet(),
      maximumAgeDifferenceYears: maxAge,
      remarriageMaximumAgeDifferenceYears: maxRemarriageAge,
      ageDirectionByViewerGender: parsedDirections,
      remarriageAgeDirection: remarriageDirection,
      remarriageActivation: remarriageActivation,
      excludeSameVillage: excludeVillage,
      requireLocationForMatch: requireLocation,
      requireGotraData: requireGotra,
      nearbyCitiesByCity: parsedNearby,
      prohibitedGotraPairs: gotraPairs.cast<String>().toSet(),
    );
    if (!result.isValid) {
      throw const FormatException('Invalid matching configuration.');
    }
    return result;
  }
}

class RegistrationAgeConfiguration {
  const RegistrationAgeConfiguration({required this.minimumAge});
  final int? minimumAge;

  bool get isValid => minimumAge != null && minimumAge! >= 0;
}

class MatchingRules {
  MatchingRules._();

  static bool excludedIfUnknown(Object? status) => status is! bool || status;

  static List<T> eligibleCandidates<T>({
    required Iterable<T> candidates,
    required String selfProfileId,
    required Iterable<String> blockedProfileIds,
    required String Function(T profile) profileId,
    required bool Function(T profile) isHidden,
    required bool Function(T profile) relationshipCompleted,
  }) {
    final selfId = selfProfileId.trim();
    final blocked = blockedProfileIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
    final seen = <String>{};
    final result = <T>[];
    for (final profile in candidates) {
      final id = profileId(profile).trim();
      if (id.isEmpty ||
          id == selfId ||
          blocked.contains(id) ||
          isHidden(profile) ||
          relationshipCompleted(profile) ||
          !seen.add(id)) {
        continue;
      }
      result.add(profile);
    }
    return result;
  }

  static int age(DateTime birthDate, [DateTime? on]) {
    final now = on ?? DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  static bool isRegistrationAgeValid(
    DateTime birthDate, {
    RegistrationAgeConfiguration? configuration,
    DateTime? on,
  }) {
    final minimum = configuration?.minimumAge;
    if (configuration == null || !configuration.isValid || minimum == null) {
      return false;
    }
    return age(birthDate, on) >= minimum;
  }

  /// Returns false unless every matching rule is supplied and valid.
  static bool profileMatches({
    required MatchingConfiguration? configuration,
    required String gender,
    required DateTime birthDate,
    required String maritalStatus,
    required String manglik,
    required String category,
    required String village,
    required String? city,
    required List<String> gotras,
    required String candidateGender,
    required DateTime candidateBirthDate,
    required String candidateMaritalStatus,
    required String candidateManglik,
    required String candidateCategory,
    required String candidateVillage,
    required String? candidateCity,
    required List<String> candidateGotras,
    required bool relationshipCompleted,
    bool hidden = false,
  }) {
    final rules = configuration;
    if (rules == null || !rules.isValid || relationshipCompleted || hidden) {
      return false;
    }
    if (!rules.allowedGenderPairs!.contains('$gender|$candidateGender')) {
      return false;
    }
    final values = {
      'category': (category, candidateCategory),
      'maritalStatus': (maritalStatus, candidateMaritalStatus),
      'manglik': (manglik, candidateManglik),
    };
    for (final field in rules.requiredEqualFields!) {
      final (left, right) = values[field]!;
      if (left.toLowerCase() != right.toLowerCase()) return false;
    }

    bool isRemarriageOrNatara(String status) {
      final normalized = status.toLowerCase().trim();
      return normalized == 'remarriage' || normalized == 'natara';
    }

    final viewerIsRemarriage = isRemarriageOrNatara(maritalStatus);
    final candidateIsRemarriage = isRemarriageOrNatara(candidateMaritalStatus);
    final isRemarriage = switch (rules.remarriageActivation!) {
      RemarriageActivation.viewerOnly => viewerIsRemarriage,
      RemarriageActivation.candidateOnly => candidateIsRemarriage,
      RemarriageActivation.either =>
        viewerIsRemarriage || candidateIsRemarriage,
      RemarriageActivation.both => viewerIsRemarriage && candidateIsRemarriage,
    };
    final maxDifference = isRemarriage
        ? rules.remarriageMaximumAgeDifferenceYears!
        : rules.maximumAgeDifferenceYears!;
    final viewerAge = age(birthDate);
    final candidateAge = age(candidateBirthDate);
    if ((viewerAge - candidateAge).abs() > maxDifference) return false;
    if (!isRemarriage) {
      final direction = rules.ageDirectionByViewerGender![gender];
      if (direction == null) return false;
      if (direction == AgeDirection.candidateYoungerOrEqual &&
          candidateAge > viewerAge) {
        return false;
      }
      if (direction == AgeDirection.candidateOlderOrEqual &&
          candidateAge < viewerAge) {
        return false;
      }
    } else if (!_ageDirectionAllows(
      rules.remarriageAgeDirection!,
      viewerAge,
      candidateAge,
    )) {
      return false;
    }

    if (rules.excludeSameVillage! &&
        village.trim().isNotEmpty &&
        village.trim().toLowerCase() == candidateVillage.trim().toLowerCase()) {
      return false;
    }
    if (rules.requireLocationForMatch! &&
        (city == null || candidateCity == null)) {
      return false;
    }
    if (city != null && candidateCity != null) {
      final allowed = rules.nearbyCitiesByCity![city.trim()];
      if (allowed == null ||
          !allowed
              .map((value) => value.toLowerCase())
              .contains(candidateCity.trim().toLowerCase())) {
        return false;
      }
    }
    if (rules.requireGotraData! &&
        (gotras.isEmpty || candidateGotras.isEmpty)) {
      return false;
    }
    final prohibited = rules.prohibitedGotraPairs!;
    if (gotras.any(
      (left) =>
          candidateGotras.any((right) => prohibited.contains('$left|$right')),
    )) {
      return false;
    }
    return true;
  }

  static bool _ageDirectionAllows(
    AgeDirection direction,
    int viewerAge,
    int candidateAge,
  ) => switch (direction) {
    AgeDirection.any => true,
    AgeDirection.candidateYoungerOrEqual => candidateAge <= viewerAge,
    AgeDirection.candidateOlderOrEqual => candidateAge >= viewerAge,
  };
}
