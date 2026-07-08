import '../core/api_client.dart';
import '../core/result.dart';
import '../models/land_listing.dart';

abstract class ListingsService {
  Future<Result<List<LandListing>>> getListings();
  Future<Result<LandListing>> getListingDetail(String title);
  Future<Result<void>> requestVisit(String title);
}

class MockListingsService implements ListingsService {
  final ApiClient _client;
  MockListingsService(this._client);

  @override
  Future<Result<List<LandListing>>> getListings() async {
    final res = await _client.get('/listings');
    return res.when(ok: (_) => const Result.ok(LandListing.sample), error: (m) => Result.error(m));
  }

  @override
  Future<Result<LandListing>> getListingDetail(String title) async {
    final res = await _client.get('/listings/detail', query: {'title': title});
    return res.when(
      ok: (_) {
        final match = LandListing.sample.where((l) => l.title == title).toList();
        if (match.isEmpty) return const Result.error('Listing not found.');
        return Result.ok(match.first);
      },
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<void>> requestVisit(String title) async {
    final res = await _client.post('/listings/request-visit', body: {'title': title});
    return res.when(ok: (_) => const Result.ok(null), error: (m) => Result.error(m));
  }
}
