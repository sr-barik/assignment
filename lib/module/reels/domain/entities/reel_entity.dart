class ReelEntity {
  final String id;
  final String videoUrl;
  final String username;
  final String caption;
  final int likes;
  final String profileImage;

  const ReelEntity({
    required this.id,
    required this.videoUrl,
    required this.username,
    required this.caption,
    required this.likes,
    required this.profileImage,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReelEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'ReelEntity(id: $id, username: $username)';
}
