import '../core/api_client.dart';
import '../core/result.dart';
import '../models/cooperative.dart';

abstract class CooperativeService {
  Future<Result<List<Cooperative>>> listCooperatives();
  Future<Result<void>> joinCooperative(String name);
  Future<Result<List<CooperativeContribution>>> getContributions(String name);
}

class MockCooperativeService implements CooperativeService {
  final ApiClient _client;
  MockCooperativeService(this._client);

  @override
  Future<Result<List<Cooperative>>> listCooperatives() async {
    final res = await _client.get('/cooperatives');
    return res.when(ok: (_) => Result.ok(_cooperatives), error: (m) => Result.error(m));
  }

  @override
  Future<Result<void>> joinCooperative(String name) async {
    final res = await _client.post('/cooperatives/join', body: {'name': name});
    return res.when(ok: (_) => const Result.ok(null), error: (m) => Result.error(m));
  }

  @override
  Future<Result<List<CooperativeContribution>>> getContributions(String name) async {
    final res = await _client.get('/cooperatives/contributions', query: {'name': name});
    return res.when(ok: (_) => Result.ok(_contributions), error: (m) => Result.error(m));
  }

  static final List<Cooperative> _cooperatives = [
    const Cooperative(
      name: 'Kisii fertilizer buying group',
      county: 'Kisii county',
      kind: CooperativeKind.inputBuying,
      memberCount: 34,
      targetKsh: 500000,
      raisedKsh: 340000,
      description: 'Pooling orders for DAP and CAN fertilizer to unlock wholesale pricing this planting season.',
    ),
    const Cooperative(
      name: "Murang'a maize bulking circle",
      county: "Murang'a county",
      kind: CooperativeKind.produceBulking,
      memberCount: 21,
      targetKsh: 1200000,
      raisedKsh: 1050000,
      description: 'Combining harvests to negotiate directly with millers instead of selling individually to brokers.',
    ),
    const Cooperative(
      name: 'Machakos women savings chama',
      county: 'Machakos county',
      kind: CooperativeKind.savings,
      memberCount: 18,
      targetKsh: 360000,
      raisedKsh: 198000,
      description: 'Monthly contributions toward irrigation equipment, rotating payout each quarter.',
    ),
  ];

  static final List<CooperativeContribution> _contributions = [
    CooperativeContribution(memberName: 'Grace W.', amountKsh: 5000, date: DateTime.now().subtract(const Duration(days: 2))),
    CooperativeContribution(memberName: 'Peter K.', amountKsh: 5000, date: DateTime.now().subtract(const Duration(days: 5))),
    CooperativeContribution(memberName: 'James M.', amountKsh: 3000, date: DateTime.now().subtract(const Duration(days: 9))),
  ];
}
