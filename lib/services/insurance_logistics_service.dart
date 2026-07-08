import '../core/api_client.dart';
import '../core/result.dart';
import '../models/insurance_logistics.dart';

abstract class InsuranceLogisticsService {
  Future<Result<List<InsurancePlan>>> listInsurancePlans();
  Future<Result<List<LogisticsProvider>>> listLogisticsProviders();
}

class MockInsuranceLogisticsService implements InsuranceLogisticsService {
  final ApiClient _client;
  MockInsuranceLogisticsService(this._client);

  @override
  Future<Result<List<InsurancePlan>>> listInsurancePlans() async {
    final res = await _client.get('/insurance/plans');
    return res.when(ok: (_) => const Result.ok(_plans), error: (m) => Result.error(m));
  }

  @override
  Future<Result<List<LogisticsProvider>>> listLogisticsProviders() async {
    final res = await _client.get('/logistics/providers');
    return res.when(ok: (_) => const Result.ok(_providers), error: (m) => Result.error(m));
  }

  static const List<InsurancePlan> _plans = [
    InsurancePlan(
      name: 'Drought index cover',
      provider: 'ACRE Africa',
      coverageType: 'Weather index',
      premiumKshPerSeason: 1200,
      coverageKsh: 30000,
      description: 'Automatic payout triggered by satellite rainfall data if drought conditions are detected in your area, no claims paperwork.',
    ),
    InsurancePlan(
      name: 'Crop multi-peril',
      provider: 'APA Insurance',
      coverageType: 'Crop',
      premiumKshPerSeason: 2500,
      coverageKsh: 60000,
      description: 'Covers loss from drought, flooding, and pest outbreaks for one growing season.',
    ),
    InsurancePlan(
      name: 'Livestock cover',
      provider: 'CIC Insurance',
      coverageType: 'Livestock',
      premiumKshPerSeason: 1800,
      coverageKsh: 40000,
      description: 'Covers death or theft of insured livestock, including dairy cattle and poultry units.',
    ),
  ];

  static const List<LogisticsProvider> _providers = [
    LogisticsProvider(name: 'Machakos haulers co-op', vehicleType: 'Lorry', capacityTons: 7, pricePerKmKsh: 85, isAvailableNow: true),
    LogisticsProvider(name: 'Quick move pickup', vehicleType: 'Pickup', capacityTons: 1.5, pricePerKmKsh: 40, isAvailableNow: true),
    LogisticsProvider(name: 'Boda produce runners', vehicleType: 'Motorbike', capacityTons: 0.2, pricePerKmKsh: 15, isAvailableNow: false),
  ];
}
