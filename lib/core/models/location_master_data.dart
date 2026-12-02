class LocationMasterData {
  const LocationMasterData({
    required this.states,
    required this.districtsByState,
    required this.tehsilsByDistrict,
    required this.citiesByDistrict,
    required this.villagesByCity,
  });

  static const empty = LocationMasterData(
    states: [],
    districtsByState: {},
    tehsilsByDistrict: {},
    citiesByDistrict: {},
    villagesByCity: {},
  );

  final List<String> states;
  final Map<String, List<String>> districtsByState;
  final Map<String, List<String>> tehsilsByDistrict;
  final Map<String, List<String>> citiesByDistrict;
  final Map<String, List<String>> villagesByCity;

  bool get isConfigured =>
      states.isNotEmpty &&
      districtsByState.isNotEmpty &&
      tehsilsByDistrict.isNotEmpty &&
      citiesByDistrict.isNotEmpty &&
      villagesByCity.isNotEmpty;

  factory LocationMasterData.fromJson(Map<String, dynamic> json) {
    List<String> stringList(Object? value, String field) {
      if (value is! List ||
          value.any((item) => item is! String || item.trim().isEmpty)) {
        throw FormatException('$field must be a list of non-empty strings.');
      }
      final result = value.cast<String>();
      if (result.toSet().length != result.length) {
        throw FormatException('$field contains duplicate values.');
      }
      return List.unmodifiable(result);
    }

    Map<String, List<String>> stringListMap(Object? value, String field) {
      if (value is! Map) throw FormatException('$field must be an object.');
      final result = <String, List<String>>{};
      for (final entry in value.entries) {
        if (entry.key is! String) {
          throw FormatException('$field keys must be strings.');
        }
        result[entry.key as String] = stringList(
          entry.value,
          '$field.${entry.key}',
        );
      }
      return Map.unmodifiable(result);
    }

    final data = LocationMasterData(
      states: stringList(json['states'], 'states'),
      districtsByState: stringListMap(
        json['districtsByState'],
        'districtsByState',
      ),
      tehsilsByDistrict: stringListMap(
        json['tehsilsByDistrict'],
        'tehsilsByDistrict',
      ),
      citiesByDistrict: stringListMap(
        json['citiesByDistrict'],
        'citiesByDistrict',
      ),
      villagesByCity: stringListMap(json['villagesByCity'], 'villagesByCity'),
    );
    final districtNames = data.districtsByState.values
        .expand((items) => items)
        .toSet();
    final cityNames = data.citiesByDistrict.values
        .expand((items) => items)
        .toSet();
    final validHierarchy =
        data.districtsByState.keys.every(data.states.contains) &&
        data.tehsilsByDistrict.keys.every(districtNames.contains) &&
        data.citiesByDistrict.keys.every(districtNames.contains) &&
        data.villagesByCity.keys.every(cityNames.contains);
    if (!data.isConfigured || !validHierarchy) {
      throw const FormatException(
        'Location master data is incomplete or has invalid hierarchy.',
      );
    }
    return data;
  }
}
