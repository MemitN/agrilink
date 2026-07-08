enum DiagnosisSeverity { low, moderate, severe }

class DiagnosisResult {
  final String issueName;
  final double confidence; // 0.0 - 1.0
  final DiagnosisSeverity severity;
  final String description;
  final List<String> recommendedActions;
  final List<String> recommendedProducts;

  const DiagnosisResult({
    required this.issueName,
    required this.confidence,
    required this.severity,
    required this.description,
    required this.recommendedActions,
    required this.recommendedProducts,
  });

  String get confidencePercent => '${(confidence * 100).round()}%';

  String get severityLabel {
    switch (severity) {
      case DiagnosisSeverity.low:
        return 'Low risk';
      case DiagnosisSeverity.moderate:
        return 'Moderate risk';
      case DiagnosisSeverity.severe:
        return 'Severe, act now';
    }
  }
}

class DiagnosisHistoryEntry {
  final String cropName;
  final String issueName;
  final DateTime date;
  final DiagnosisSeverity severity;

  const DiagnosisHistoryEntry({
    required this.cropName,
    required this.issueName,
    required this.date,
    required this.severity,
  });
}
