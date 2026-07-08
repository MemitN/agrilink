import '../core/api_client.dart';
import '../core/result.dart';
import '../models/advisory.dart';

abstract class AdvisoryService {
  Future<Result<List<ExtensionOfficer>>> listOfficers();
  Future<Result<List<ChatMessage>>> getConversation(String officerName);
  Future<Result<ChatMessage>> sendMessage(String officerName, String text);
}

class MockAdvisoryService implements AdvisoryService {
  final ApiClient _client;
  final List<ChatMessage> _conversation = [
    ChatMessage(text: 'Hello, I noticed yellowing on my maize lower leaves. Any advice?', sender: ChatSender.farmer, timestamp: DateTime.now().subtract(const Duration(hours: 3))),
    ChatMessage(text: 'That sounds like nitrogen deficiency. Can you upload a photo using the diagnosis tool? I can confirm and suggest a fertilizer plan.', sender: ChatSender.officer, timestamp: DateTime.now().subtract(const Duration(hours: 2, minutes: 50))),
  ];

  MockAdvisoryService(this._client);

  @override
  Future<Result<List<ExtensionOfficer>>> listOfficers() async {
    final res = await _client.get('/advisory/officers');
    return res.when(ok: (_) => const Result.ok(_officers), error: (m) => Result.error(m));
  }

  @override
  Future<Result<List<ChatMessage>>> getConversation(String officerName) async {
    final res = await _client.get('/advisory/conversation', query: {'officer': officerName});
    return res.when(ok: (_) => Result.ok(List.unmodifiable(_conversation)), error: (m) => Result.error(m));
  }

  @override
  Future<Result<ChatMessage>> sendMessage(String officerName, String text) async {
    final res = await _client.post('/advisory/send', body: {'officer': officerName, 'text': text});
    return res.when(
      ok: (_) {
        final msg = ChatMessage(text: text, sender: ChatSender.farmer, timestamp: DateTime.now());
        _conversation.add(msg);
        return Result.ok(msg);
      },
      error: (m) => Result.error(m),
    );
  }

  static const List<ExtensionOfficer> _officers = [
    ExtensionOfficer(name: 'Dr. Wanjiru Kamau', specialty: 'Crop pathology', county: 'Kiambu county', isOnline: true, rating: 4.8),
    ExtensionOfficer(name: 'Samuel Otieno', specialty: 'Soil and fertilizer advisory', county: 'Kisii county', isOnline: true, rating: 4.6),
    ExtensionOfficer(name: 'Mary Achieng', specialty: 'Livestock and poultry', county: 'Kiambu county', isOnline: false, rating: 4.9),
  ];
}
