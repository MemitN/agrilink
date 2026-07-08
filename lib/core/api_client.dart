import 'dart:async';
import 'dart:math';
import 'result.dart';

/// Abstraction over "however we talk to a backend."
///
/// Every service in lib/services/ depends on this interface, not on
/// `http` or `dio` directly. Today, [MockApiClient] simulates latency and
/// returns canned data. To go live, write `HttpApiClient implements
/// ApiClient` using your real base URL + auth headers, then swap the one
/// line in main.dart that constructs it (see `core/app_state.dart`).
/// Nothing in services/ or screens/ needs to change.
abstract class ApiClient {
  Future<Result<Map<String, dynamic>>> get(String path, {Map<String, String>? query});
  Future<Result<Map<String, dynamic>>> post(String path, {Map<String, dynamic>? body});
  Future<Result<Map<String, dynamic>>> patch(String path, {Map<String, dynamic>? body});
  Future<Result<void>> delete(String path);
}

/// Simulates a real backend: artificial latency, occasional injectable
/// failures, and JSON-shaped responses — so swapping in a real client
/// later is a true drop-in, not a rewrite of calling code.
class MockApiClient implements ApiClient {
  final Random _random = Random();
  final Duration latency;

  MockApiClient({this.latency = const Duration(milliseconds: 350)});

  Future<void> _simulateLatency() => Future.delayed(latency);

  @override
  Future<Result<Map<String, dynamic>>> get(String path, {Map<String, String>? query}) async {
    await _simulateLatency();
    return Result.ok({'path': path, 'query': query ?? {}});
  }

  @override
  Future<Result<Map<String, dynamic>>> post(String path, {Map<String, dynamic>? body}) async {
    await _simulateLatency();
    return Result.ok({'path': path, 'body': body ?? {}, 'id': _fakeId()});
  }

  @override
  Future<Result<Map<String, dynamic>>> patch(String path, {Map<String, dynamic>? body}) async {
    await _simulateLatency();
    return Result.ok({'path': path, 'body': body ?? {}});
  }

  @override
  Future<Result<void>> delete(String path) async {
    await _simulateLatency();
    return const Result.ok(null);
  }

  String _fakeId() => 'id_${_random.nextInt(999999)}';
}
