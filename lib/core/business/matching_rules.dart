class MatchingRules {
  MatchingRules._();

  static int age(DateTime birthDate, [DateTime? on]) {
    final now = on ?? DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  static bool isRegistrationAgeValid(DateTime birthDate) {
    final ageValue = age(birthDate);
    return ageValue >= 21 && ageValue >= 14;
  }

  static bool profileMatches({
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
    required List<String> nearbyCities,
    bool hidden = false,
    List<String> restrictedGotras = const [],
  }) {
    if (relationshipCompleted || hidden) return false;
    if (category != candidateCategory ||
        maritalStatus != candidateMaritalStatus) {
      return false;
    }
    if (manglik.toLowerCase() != candidateManglik.toLowerCase()) return false;
    if (gender == candidateGender) return false;

    final a = age(birthDate);
    final b = age(candidateBirthDate);
    if (maritalStatus == 'remarriage') {
      if ((a - b).abs() > 3) return false;
    } else if (gender == 'male') {
      if (candidateGender != 'female' || b > a || a - b > 3) return false;
    } else if (gender == 'female') {
      if (candidateGender != 'male' || b < a || b - a > 3) return false;
    }

    final ownVillage = village.trim().toLowerCase();
    final otherVillage = candidateVillage.trim().toLowerCase();
    if (ownVillage.isNotEmpty && ownVillage == otherVillage) return false;

    if (city != null &&
        candidateCity != null &&
        city.trim().isNotEmpty &&
        candidateCity.trim().isNotEmpty) {
      final allowed = nearbyCities.map((e) => e.trim().toLowerCase()).toSet();
      final candidate = candidateCity.trim().toLowerCase();
      final own = city.trim().toLowerCase();
      if (allowed.isNotEmpty &&
          candidate != own &&
          !allowed.contains(candidate)) {
        return false;
      }
    }

    final prohibited = <String>{
      ...restrictedGotras,
    }.map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty).toSet();
    return !candidateGotras.any(
      (e) => prohibited.contains(e.trim().toLowerCase()),
    );
  }
}
