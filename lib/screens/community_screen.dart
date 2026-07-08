import 'package:flutter/material.dart';
import '../core/app_route.dart';
import '../core/haptics.dart';
import '../core/service_locator.dart';
import '../models/community.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: AsyncBuilder<List<CommunityGroup>>(
        load: () => ServiceLocator.community.listGroups(),
        skeleton: const SkeletonList(count: 3),
        builder: (context, groups) {
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpace.lg),
            itemCount: groups.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpace.sm),
            itemBuilder: (context, index) {
              final group = groups[index];
              return _GroupCard(
                group: group,
                onTap: () => Navigator.of(context).push(
                  AppRoute.to(CommunityFeedScreen(group: group)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final CommunityGroup group;
  final VoidCallback onTap;
  const _GroupCard({required this.group, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md + 2),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColors.parchmentDeep, shape: BoxShape.circle),
                child: Icon(Icons.groups_outlined, color: AppColors.forest, size: 22),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.name, style: AppType.display(size: 15)),
                    Text(group.description, style: AppType.body(size: 12, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${group.memberCount} members · ${group.county}', style: AppType.body(size: 11, color: AppColors.textHint)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}

class CommunityFeedScreen extends StatefulWidget {
  final CommunityGroup group;
  const CommunityFeedScreen({super.key, required this.group});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  List<CommunityPost>? _posts;
  final _composerController = TextEditingController();

  Future<void> _post() async {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    final result = await ServiceLocator.community.createPost(widget.group.name, text);
    result.when(
      ok: (post) {
        AppHaptics.confirm();
        _composerController.clear();
        setState(() => _posts = [post, ...(_posts ?? [])]);
      },
      error: (m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m))),
    );
  }

  Future<void> _like(CommunityPost post) async {
    final result = await ServiceLocator.community.likePost(post.id);
    result.when(
      ok: (updated) {
        AppHaptics.tick();
        setState(() {
          _posts = _posts?.map((p) => p.id == updated.id ? updated : p).toList();
        });
      },
      error: (_) {},
    );
  }

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name)),
      body: Column(
        children: [
          Expanded(
            child: _posts == null
                ? AsyncBuilder<List<CommunityPost>>(
                    load: () => ServiceLocator.community.getFeed(widget.group.name),
                    skeleton: const SkeletonList(count: 3),
                    builder: (context, posts) {
                      _posts = posts;
                      return _buildFeedList(posts);
                    },
                  )
                : _buildFeedList(_posts!),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _composerController,
                      decoration: const InputDecoration(hintText: 'Share something with the group...'),
                      style: AppType.body(size: 13),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  IconButton(
                    onPressed: _post,
                    style: IconButton.styleFrom(backgroundColor: AppColors.forest, foregroundColor: AppColors.textOnDark),
                    icon: const Icon(Icons.send, size: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedList(List<CommunityPost> posts) {
    if (posts.isEmpty) {
      return const EmptyState(
        icon: Icons.forum_outlined,
        title: 'No posts yet',
        message: 'Be the first to share something with this group.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpace.lg),
      itemCount: posts.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpace.md),
      itemBuilder: (context, index) => _PostCard(post: posts[index], onLike: () => _like(posts[index])),
    );
  }
}

class _PostCard extends StatelessWidget {
  final CommunityPost post;
  final VoidCallback onLike;
  const _PostCard({required this.post, required this.onLike});

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: AppColors.parchmentDeep, shape: BoxShape.circle),
                  child: Icon(Icons.person_outline, size: 16, color: AppColors.forest),
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.authorName, style: AppType.body(size: 12, weight: FontWeight.w500)),
                      Text(_timeAgo(post.timestamp), style: AppType.body(size: 10, color: AppColors.textHint)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(post.text, style: AppType.body(size: 13)),
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                InkWell(
                  onTap: onLike,
                  child: Row(
                    children: [
                      Icon(Icons.favorite_border, size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text('${post.likeCount}', style: AppType.body(size: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.lg),
                Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${post.replies.length}', style: AppType.body(size: 12, color: AppColors.textSecondary)),
              ],
            ),
            if (post.replies.isNotEmpty) ...[
              const SizedBox(height: AppSpace.sm),
              ...post.replies.map((r) => Padding(
                    padding: const EdgeInsets.only(top: 6, left: AppSpace.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(width: 2, height: 28, color: AppColors.cardBorder, margin: const EdgeInsets.only(right: 8)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.authorName, style: AppType.body(size: 11, weight: FontWeight.w500, color: AppColors.textSecondary)),
                              Text(r.text, style: AppType.body(size: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
