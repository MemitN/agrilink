import '../core/api_client.dart';
import '../core/result.dart';
import '../models/soil_test.dart';

abstract class SoilService {
  Future<Result<List<SoilTestResult>>> getTestResults();
  Future<Result<SoilTestResult>> requestNewTest(String plotName);
}

class MockSoilService implements SoilService {
  final ApiClient _client;
  MockSoilService(this._client);

  @override
  Future<Result<List<SoilTestResult>>> getTestResults() async {
    final res = await _client.get('/soil/results');
    return res.when(ok: (_) => Result.ok(_results), error: (m) => Result.error(m));
  }

  @override
  Future<Result<SoilTestResult>> requestNewTest(String plotName) async {
    final res = await _client.post('/soil/request', body: {'plot': plotName});
    return res.when(ok: (_) => Result.ok(_results.first), error: (m) => Result.error(m));
  }

  static final List<SoilTestResult> _results = [
    SoilTestResult(
      plotName: 'Maize plot, 5 acres',
      testDate: DateTime.now().subtract(const Duration(days: 14)),
      ph: 5.2,
      nutrients: const [
        SoilNutrient(name: 'Nitrogen (N)', level: NutrientLevel.low, value: '8 mg/kg'),
        SoilNutrient(name: 'Phosphorus (P)', level: NutrientLevel.adequate, value: '22 mg/kg'),
        SoilNutrient(name: 'Potassium (K)', level: NutrientLevel.adequate, value: '180 mg/kg'),
      ],
      recommendations: const [
        'Soil is moderately acidic, consider agricultural lime before next planting',
        'Nitrogen is low, split-apply nitrogen fertilizer across the growing season rather than all at once',
      ],
      recommendedFertilizers: const ['Agricultural lime', 'CAN (Calcium Ammonium Nitrate)', 'NPK 17:17:17 as a base dressing'],
    ),
  ];
}
