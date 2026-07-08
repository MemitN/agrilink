import 'api_client.dart';
import '../services/diagnosis_service.dart';
import '../services/weather_service.dart';
import '../services/cooperative_service.dart';
import '../services/storage_service.dart';
import '../services/soil_service.dart';
import '../services/advisory_service.dart';
import '../services/insurance_logistics_service.dart';
import '../services/landowner_service.dart';
import '../services/auth_service.dart';
import '../services/listings_service.dart';
import '../services/marketplace_service.dart';
import '../services/notifications_service.dart';
import '../services/community_service.dart';

/// Single place that constructs every service the app uses. This is the
/// one file to change when moving off mocks: swap `MockApiClient()` for a
/// real `HttpApiClient(baseUrl: ..., authToken: ...)`, and every service
/// below keeps working unchanged since they only depend on [ApiClient].
class ServiceLocator {
  ServiceLocator._();

  static final ApiClient apiClient = MockApiClient();

  static final AuthService auth = MockAuthService(apiClient);
  static final ListingsService listings = MockListingsService(apiClient);
  static final MarketplaceService marketplace = MockMarketplaceService(apiClient);
  static final NotificationsService notifications = MockNotificationsService(apiClient);
  static final CommunityService community = MockCommunityService(apiClient);

  static final DiagnosisService diagnosis = MockDiagnosisService(apiClient);
  static final WeatherService weather = MockWeatherService(apiClient);
  static final CooperativeService cooperative = MockCooperativeService(apiClient);
  static final StorageService storage = MockStorageService(apiClient);
  static final SoilService soil = MockSoilService(apiClient);
  static final AdvisoryService advisory = MockAdvisoryService(apiClient);
  static final InsuranceLogisticsService insuranceLogistics = MockInsuranceLogisticsService(apiClient);
  static final LandownerService landowner = MockLandownerService(apiClient);
}
