import '../core/api_client.dart';
import '../core/result.dart';
import '../models/community.dart';

abstract class CommunityService {
  Future<Result<List<CommunityGroup>>> listGroups();
  Future<Result<List<CommunityPost>>> getFeed(String groupName);
  Future<Result<CommunityPost>> createPost(String groupName, String text);
  Future<Result<CommunityPost>> addReply(String postId, String text);
  Future<Result<CommunityPost>> likePost(String postId);
}

class MockCommunityService implements CommunityService {
  final ApiClient _client;
  final List<CommunityPost> _posts = [
    CommunityPost(
      id: 'p1',
      authorName: 'Grace Wanjiru',
      groupName: 'Kisii farmers community',
      text: 'Anyone dealt with tomato leafminer this season? Mine started showing winding trails on the leaves yesterday.',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      replies: [
        CommunityReply(
          authorName: 'Peter Kamau',
          text: 'Yes, hit my plot last month. Pheromone traps plus removing affected leaves early really helped.',
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        ),
      ],
      likeCount: 6,
    ),
    CommunityPost(
      id: 'p2',
      authorName: 'Samuel Otieno',
      groupName: 'Kisii farmers community',
      text: 'Maize prices dropped again this week. Holding onto my harvest a bit longer, anyone else doing the same?',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      replies: const [],
      likeCount: 11,
    ),
    CommunityPost(
      id: 'p3',
      authorName: "Mary Achieng'",
      groupName: "Murang'a maize bulking circle",
      text: "Reminder: bulking circle deadline for this round is Friday. We're at 87% of target so far.",
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      replies: const [],
      likeCount: 4,
    ),
  ];

  MockCommunityService(this._client);

  @override
  Future<Result<List<CommunityGroup>>> listGroups() async {
    final res = await _client.get('/community/groups');
    return res.when(ok: (_) => const Result.ok(_groups), error: (m) => Result.error(m));
  }

  @override
  Future<Result<List<CommunityPost>>> getFeed(String groupName) async {
    final res = await _client.get('/community/feed', query: {'group': groupName});
    return res.when(
      ok: (_) => Result.ok(_posts.where((p) => p.groupName == groupName).toList()),
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<CommunityPost>> createPost(String groupName, String text) async {
    if (text.trim().isEmpty) return const Result.error('Write something before posting.');
    final res = await _client.post('/community/post', body: {'group': groupName, 'text': text});
    return res.when(
      ok: (data) {
        final post = CommunityPost(
          id: data['id'] as String? ?? 'p${_posts.length + 1}',
          authorName: 'You',
          groupName: groupName,
          text: text,
          timestamp: DateTime.now(),
          replies: const [],
          likeCount: 0,
        );
        _posts.insert(0, post);
        return Result.ok(post);
      },
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<CommunityPost>> addReply(String postId, String text) async {
    if (text.trim().isEmpty) return const Result.error('Write a reply first.');
    final res = await _client.post('/community/reply', body: {'postId': postId, 'text': text});
    return res.when(
      ok: (_) {
        final index = _posts.indexWhere((p) => p.id == postId);
        if (index == -1) return const Result.error('Post not found.');
        final updated = _posts[index].copyWithReply(
          CommunityReply(authorName: 'You', text: text, timestamp: DateTime.now()),
        );
        _posts[index] = updated;
        return Result.ok(updated);
      },
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<CommunityPost>> likePost(String postId) async {
    final res = await _client.post('/community/like', body: {'postId': postId});
    return res.when(
      ok: (_) {
        final index = _posts.indexWhere((p) => p.id == postId);
        if (index == -1) return const Result.error('Post not found.');
        final updated = _posts[index].copyWithLike();
        _posts[index] = updated;
        return Result.ok(updated);
      },
      error: (m) => Result.error(m),
    );
  }

  static const List<CommunityGroup> _groups = [
    CommunityGroup(
      name: 'Kisii farmers community',
      county: 'Kisii county',
      memberCount: 412,
      description: 'General discussion, pest alerts, and market tips for Kisii-area farmers.',
    ),
    CommunityGroup(
      name: "Murang'a maize bulking circle",
      county: "Murang'a county",
      memberCount: 21,
      description: 'Coordination space for the maize bulking cooperative.',
    ),
    CommunityGroup(
      name: 'Greenhouse growers Kenya',
      county: 'Nationwide',
      memberCount: 856,
      description: 'Tips, troubleshooting, and supplier recommendations for greenhouse farming.',
    ),
  ];
}
