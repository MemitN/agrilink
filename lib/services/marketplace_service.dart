import '../core/api_client.dart';
import '../core/result.dart';
import '../models/produce_listing.dart';
import '../models/advisory.dart' show ChatMessage, ChatSender;

abstract class MarketplaceService {
  Future<Result<List<ProduceListing>>> getListings();
  Future<Result<void>> postProduce({required String crop, required String county, required double quantity, required String unit, required int priceKsh});
  Future<Result<List<ChatMessage>>> getConversation(String withWhom);
  Future<Result<ChatMessage>> sendMessage(String withWhom, String text);
}

class MockMarketplaceService implements MarketplaceService {
  final ApiClient _client;
  final Map<String, List<ChatMessage>> _conversations = {};

  MockMarketplaceService(this._client);

  @override
  Future<Result<List<ProduceListing>>> getListings() async {
    final res = await _client.get('/marketplace/listings');
    return res.when(ok: (_) => const Result.ok(ProduceListing.sample), error: (m) => Result.error(m));
  }

  @override
  Future<Result<void>> postProduce({
    required String crop,
    required String county,
    required double quantity,
    required String unit,
    required int priceKsh,
  }) async {
    if (crop.trim().isEmpty) return const Result.error('Please enter a crop name.');
    if (quantity <= 0) return const Result.error('Quantity must be greater than zero.');
    if (priceKsh <= 0) return const Result.error('Price must be greater than zero.');

    final res = await _client.post('/marketplace/post', body: {
      'crop': crop,
      'county': county,
      'quantity': quantity,
      'unit': unit,
      'price': priceKsh,
    });
    return res.when(ok: (_) => const Result.ok(null), error: (m) => Result.error(m));
  }

  @override
  Future<Result<List<ChatMessage>>> getConversation(String withWhom) async {
    final res = await _client.get('/marketplace/conversation', query: {'with': withWhom});
    return res.when(
      ok: (_) {
        _conversations.putIfAbsent(withWhom, () => [
              ChatMessage(
                text: 'Hi, is the maize still available?',
                sender: ChatSender.farmer,
                timestamp: DateTime.now().subtract(const Duration(hours: 5)),
              ),
              ChatMessage(
                text: 'Yes, 500 bags ready for pickup this week.',
                sender: ChatSender.officer,
                timestamp: DateTime.now().subtract(const Duration(hours: 4, minutes: 50)),
              ),
            ]);
        return Result.ok(List.unmodifiable(_conversations[withWhom]!));
      },
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<ChatMessage>> sendMessage(String withWhom, String text) async {
    final res = await _client.post('/marketplace/send', body: {'with': withWhom, 'text': text});
    return res.when(
      ok: (_) {
        final msg = ChatMessage(text: text, sender: ChatSender.farmer, timestamp: DateTime.now());
        _conversations.putIfAbsent(withWhom, () => []).add(msg);
        return Result.ok(msg);
      },
      error: (m) => Result.error(m),
    );
  }
}
