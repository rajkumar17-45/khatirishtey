/// Family category labels are retained as identifiers, but assignment and
/// eligibility criteria must come from explicitly supplied configuration.
class FamilyCategories {
  FamilyCategories._();

  static const e = 'E';
  static const d = 'D';
  static const c = 'C';
  static const b = 'B';
  static const a = 'A';

  static const all = [e, d, c, b, a];

  static const labels = {
    e: 'Sambhal Parivar',
    d: 'Uttam Parivar',
    c: 'Ati Uttam Parivar',
    b: 'Param Uttam Pratishthit Parivar',
    a: 'Sarvottam Parivar',
  };

  /// Intentionally empty until approved criteria are supplied.
  static const FamilyCategoryConfiguration unconfigured =
      FamilyCategoryConfiguration(criteria: {});

  static String? code(String category) {
    final value = category.trim().toUpperCase();
    return all.contains(value) ? value : null;
  }
}

class FamilyCategoryConfiguration {
  const FamilyCategoryConfiguration({required this.criteria});

  /// A missing entry means the category criteria are unconfigured.
  final Map<String, String> criteria;

  bool get isConfigured => FamilyCategories.all.every((code) {
    final value = criteria[code];
    return value != null && value.trim().isNotEmpty;
  });

  String? criteriaFor(String category) {
    final code = FamilyCategories.code(category);
    final value = code == null ? null : criteria[code];
    return value == null || value.trim().isEmpty ? null : value.trim();
  }

  factory FamilyCategoryConfiguration.fromJson(Map<String, dynamic> json) {
    final raw = json['criteria'];
    if (raw is! Map) {
      throw const FormatException('Category criteria must be an object.');
    }
    final parsed = <String, String>{};
    for (final entry in raw.entries) {
      final code = FamilyCategories.code(entry.key.toString());
      final value = entry.value;
      if (code == null || value is! String || value.trim().isEmpty) {
        throw const FormatException('Invalid family category criteria.');
      }
      if (parsed.containsKey(code)) {
        throw const FormatException('Duplicate family category code.');
      }
      parsed[code] = value.trim();
    }
    return FamilyCategoryConfiguration(criteria: Map.unmodifiable(parsed));
  }
}
