import '../core/api_client.dart';
import '../core/result.dart';
import '../models/storage_and_prices.dart';

abstract class StorageService {
  Future<Result<List<StorageFacility>>> findFacilities(String county);
  Future<Result<List<CropPricePoint>>> getPriceTrends();
}

class MockStorageService implements StorageService {
  final ApiClient _client;
  MockStorageService(this._client);

  @override
  Future<Result<List<StorageFacility>>> findFacilities(String county) async {
    final res = await _client.get('/storage', query: {'county': county});
    return res.when(ok: (_) => const Result.ok(_facilities), error: (m) => Result.error(m));
  }

  @override
  Future<Result<List<CropPricePoint>>> getPriceTrends() async {
    final res = await _client.get('/prices/trends');
    return res.when(ok: (_) => const Result.ok(_prices), error: (m) => Result.error(m));
  }

  static const List<StorageFacility> _facilities = [
    StorageFacility(name: 'Kisii hermetic silo hub', county: 'Kisii county', type: 'Hermetic silo', distanceKm: 4.2, pricePerBagPerMonthKsh: 35, hasAvailability: true),
    StorageFacility(name: 'Riverside cold storage', county: 'Kiambu county', type: 'Cold storage', distanceKm: 9.8, pricePerBagPerMonthKsh: 80, hasAvailability: true),
    StorageFacility(name: 'County warehouse no. 2', county: 'Machakos county', type: 'Warehouse', distanceKm: 12.1, pricePerBagPerMonthKsh: 25, hasAvailability: false),
  ];

  static const List<CropPricePoint> _prices = [
    CropPricePoint(cropName: 'Maize', currentPriceKsh: 4200, unit: 'bag', trend: PriceTrend.falling, changePercent: -6.2, last7Days: [4600, 4550, 4500, 4400, 4350, 4280, 4200]),
    CropPricePoint(cropName: 'Beans', currentPriceKsh: 8800, unit: 'bag', trend: PriceTrend.rising, changePercent: 4.1, last7Days: [8400, 8450, 8500, 8550, 8650, 8700, 8800]),
    CropPricePoint(cropName: 'Tomatoes', currentPriceKsh: 60, unit: 'kg', trend: PriceTrend.stable, changePercent: 0.5, last7Days: [58, 59, 60, 59, 60, 60, 60]),
  ];
}
