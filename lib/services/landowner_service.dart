import '../core/api_client.dart';
import '../core/result.dart';
import '../models/landowner.dart';

abstract class LandownerService {
  Future<Result<List<OwnedListing>>> getMyListings();
  Future<Result<List<LandInquiry>>> getInquiries();
  Future<Result<void>> respondToInquiry(String inquirerName, bool accept);
}

class MockLandownerService implements LandownerService {
  final ApiClient _client;
  MockLandownerService(this._client);

  @override
  Future<Result<List<OwnedListing>>> getMyListings() async {
    final res = await _client.get('/landowner/listings');
    return res.when(ok: (_) => const Result.ok(_listings), error: (m) => Result.error(m));
  }

  @override
  Future<Result<List<LandInquiry>>> getInquiries() async {
    final res = await _client.get('/landowner/inquiries');
    return res.when(ok: (_) => Result.ok(_inquiries), error: (m) => Result.error(m));
  }

  @override
  Future<Result<void>> respondToInquiry(String inquirerName, bool accept) async {
    final res = await _client.post('/landowner/respond', body: {'name': inquirerName, 'accept': accept});
    return res.when(ok: (_) => const Result.ok(null), error: (m) => Result.error(m));
  }

  static const List<OwnedListing> _listings = [
    OwnedListing(title: '10 acres', county: 'Kisii county', status: ListingStatus.active, inquiries: 3, views: 45, priceKsh: 50000),
    OwnedListing(title: '15 acres', county: 'Machakos county', status: ListingStatus.active, inquiries: 2, views: 32, priceKsh: 80000),
  ];

  static final List<LandInquiry> _inquiries = [
    LandInquiry(inquirerName: 'James M.', listingTitle: '10 acres, Kisii', date: DateTime.now().subtract(const Duration(days: 1))),
    LandInquiry(inquirerName: 'Peter K.', listingTitle: '10 acres, Kisii', date: DateTime.now().subtract(const Duration(days: 2))),
  ];
}
