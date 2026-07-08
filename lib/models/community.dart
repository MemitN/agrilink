class CommunityGroup {
  final String name;
  final String county;
  final int memberCount;
  final String description;

  const CommunityGroup({
    required this.name,
    required this.county,
    required this.memberCount,
    required this.description,
  });
}

class CommunityReply {
  final String authorName;
  final String text;
  final DateTime timestamp;

  const CommunityReply({required this.authorName, required this.text, required this.timestamp});
}

class CommunityPost {
  final String id;
  final String authorName;
  final String groupName;
  final String text;
  final DateTime timestamp;
  final List<CommunityReply> replies;
  final int likeCount;

  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.groupName,
    required this.text,
    required this.timestamp,
    required this.replies,
    required this.likeCount,
  });

  CommunityPost copyWithReply(CommunityReply reply) {
    return CommunityPost(
      id: id,
      authorName: authorName,
      groupName: groupName,
      text: text,
      timestamp: timestamp,
      replies: [...replies, reply],
      likeCount: likeCount,
    );
  }

  CommunityPost copyWithLike() {
    return CommunityPost(
      id: id,
      authorName: authorName,
      groupName: groupName,
      text: text,
      timestamp: timestamp,
      replies: replies,
      likeCount: likeCount + 1,
    );
  }
}
