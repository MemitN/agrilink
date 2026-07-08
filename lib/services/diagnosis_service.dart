import '../core/api_client.dart';
import '../core/result.dart';
import '../models/diagnosis.dart';

/// AI crop & pest diagnosis. [analyzeImage] takes raw image bytes (from
/// camera or gallery) and returns a diagnosis. Swap [MockDiagnosisService]
/// for a real implementation that posts to your vision model endpoint —
/// the call site in the diagnosis screen doesn't change.
abstract class DiagnosisService {
  Future<Result<DiagnosisResult>> analyzeImage(List<int> imageBytes);
  Future<Result<List<DiagnosisHistoryEntry>>> getHistory();
}

class MockDiagnosisService implements DiagnosisService {
  final ApiClient _client;
  MockDiagnosisService(this._client);

  @override
  Future<Result<DiagnosisResult>> analyzeImage(List<int> imageBytes) async {
    final res = await _client.post('/diagnosis/analyze', body: {'bytes': imageBytes.length});
    return res.when(
      ok: (_) => Result.ok(_sampleResults[imageBytes.length % _sampleResults.length]),
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<List<DiagnosisHistoryEntry>>> getHistory() async {
    final res = await _client.get('/diagnosis/history');
    return res.when(
      ok: (_) => Result.ok(_history),
      error: (m) => Result.error(m),
    );
  }

  static final List<DiagnosisResult> _sampleResults = [
    const DiagnosisResult(
      issueName: 'Tuta absoluta (tomato leafminer)',
      confidence: 0.91,
      severity: DiagnosisSeverity.severe,
      description: 'Larvae are tunneling through leaves and fruit, visible as winding pale trails and small entry holes near the stem end.',
      recommendedActions: [
        'Remove and destroy affected leaves and fruit immediately',
        'Set up pheromone traps around the plot perimeter',
        'Avoid water stress, it increases susceptibility',
      ],
      recommendedProducts: ['Emamectin benzoate-based larvicide', 'Pheromone mating disruption traps'],
    ),
    const DiagnosisResult(
      issueName: 'Maize leaf rust',
      confidence: 0.84,
      severity: DiagnosisSeverity.moderate,
      description: 'Small reddish-brown pustules on leaf surfaces, typical of early-stage rust infection driven by humid conditions.',
      recommendedActions: [
        'Improve airflow by checking plant spacing',
        'Apply a protectant fungicide before pustules spread to upper leaves',
        'Monitor daily for the next week',
      ],
      recommendedProducts: ['Mancozeb-based fungicide', 'Triazole fungicide for established infections'],
    ),
    const DiagnosisResult(
      issueName: 'Nitrogen deficiency',
      confidence: 0.77,
      severity: DiagnosisSeverity.low,
      description: 'Yellowing starting at older, lower leaves in a V-shaped pattern is consistent with nitrogen deficiency rather than disease.',
      recommendedActions: [
        'Top-dress with a nitrogen-rich fertilizer',
        'Consider a soil test to confirm before the next planting cycle',
      ],
      recommendedProducts: ['CAN fertilizer', 'Urea (46% N)'],
    ),
  ];

  static final List<DiagnosisHistoryEntry> _history = [
    DiagnosisHistoryEntry(
      cropName: 'Tomato',
      issueName: 'Tuta absoluta',
      date: DateTime.now().subtract(const Duration(days: 3)),
      severity: DiagnosisSeverity.severe,
    ),
    DiagnosisHistoryEntry(
      cropName: 'Maize',
      issueName: 'Leaf rust',
      date: DateTime.now().subtract(const Duration(days: 11)),
      severity: DiagnosisSeverity.moderate,
    ),
  ];
}
