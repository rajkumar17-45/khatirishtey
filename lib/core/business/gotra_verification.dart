class GotraVerificationConfiguration {
  const GotraVerificationConfiguration({
    required this.approvedPairs,
    this.firstInputLabel,
    this.secondInputLabel,
    this.demoMode = false,
  });

  const GotraVerificationConfiguration.demo()
    : approvedPairs = null,
      firstInputLabel = 'Paternal Gotra',
      secondInputLabel = 'Maternal Gotra',
      demoMode = true;

  /// Ordered source-provided pairs. Null means no approved rule was loaded.
  final Set<String>? approvedPairs;
  final String? firstInputLabel;
  final String? secondInputLabel;
  final bool demoMode;

  bool get isValid =>
      demoMode ||
      (approvedPairs != null &&
          approvedPairs!.isNotEmpty &&
          firstInputLabel != null &&
          firstInputLabel!.trim().isNotEmpty &&
          secondInputLabel != null &&
          secondInputLabel!.trim().isNotEmpty &&
          approvedPairs!.every((pair) {
            final parts = pair.split('|');
            return parts.length == 2 &&
                parts.every((part) => part.trim().isNotEmpty);
          }));

  GotraVerificationResult verify(String? first, String? second) {
    if (demoMode) {
      if (first == null ||
          second == null ||
          first.trim().isEmpty ||
          second.trim().isEmpty) {
        return GotraVerificationResult.missingInformation;
      }
      return GotraVerificationResult.approved;
    }
    if (!isValid) return GotraVerificationResult.unconfigured;
    if (first == null ||
        second == null ||
        first.trim().isEmpty ||
        second.trim().isEmpty) {
      return GotraVerificationResult.missingInformation;
    }
    final configured = approvedPairs!.map(_normalizePair).toSet();
    if (configured.contains('${first.trim()}|${second.trim()}')) {
      return GotraVerificationResult.approved;
    }
    return GotraVerificationResult.notApproved;
  }

  static String _normalizePair(String pair) {
    final parts = pair.split('|');
    if (parts.length != 2) return pair;
    return '${parts[0].trim()}|${parts[1].trim()}';
  }

  factory GotraVerificationConfiguration.fromJson(Map<String, dynamic> json) {
    final raw = json['approvedPairs'];
    final firstLabel = json['firstInputLabel'];
    final secondLabel = json['secondInputLabel'];
    if (raw is! List ||
        raw.any((value) => value is! String) ||
        firstLabel is! String ||
        secondLabel is! String ||
        firstLabel.trim().isEmpty ||
        secondLabel.trim().isEmpty) {
      throw const FormatException('Gotra configuration is incomplete.');
    }
    final config = GotraVerificationConfiguration(
      approvedPairs: raw.cast<String>().toSet(),
      firstInputLabel: firstLabel,
      secondInputLabel: secondLabel,
    );
    if (!config.isValid) {
      throw const FormatException('Invalid Gotra pair configuration.');
    }
    return config;
  }
}

enum GotraVerificationResult {
  unconfigured,
  missingInformation,
  notApproved,
  approved,
}
