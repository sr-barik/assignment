import 'package:assignment/core/constants/firestore_constants.dart';
import 'package:assignment/module/reels/domain/entities/reel_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReelModel extends ReelEntity {
  const ReelModel({
    required super.id,
    required super.videoUrl,
    required super.username,
    required super.caption,
    required super.likes,
    required super.profileImage,
  });

  factory ReelModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ReelModel(
      id: doc.id,
      videoUrl: (data[FirestoreConstants.fieldVideoUrl] as String?) ?? '',
      username:
          (data[FirestoreConstants.fieldUsername] as String?) ?? 'unknown',
      caption: (data[FirestoreConstants.fieldCaption] as String?) ?? '',
      likes: (data[FirestoreConstants.fieldLikes] as int?) ?? 0,
      profileImage:
          (data[FirestoreConstants.fieldProfileImage] as String?) ?? '',
    );
  }

  factory ReelModel.fromJson(String id, Map<String, dynamic> json) {
    return ReelModel(
      id: id,
      videoUrl: (json[FirestoreConstants.fieldVideoUrl] as String?) ?? '',
      username:
          (json[FirestoreConstants.fieldUsername] as String?) ?? 'unknown',
      caption: (json[FirestoreConstants.fieldCaption] as String?) ?? '',
      likes: (json[FirestoreConstants.fieldLikes] as int?) ?? 0,
      profileImage:
          (json[FirestoreConstants.fieldProfileImage] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        FirestoreConstants.fieldVideoUrl: videoUrl,
        FirestoreConstants.fieldUsername: username,
        FirestoreConstants.fieldCaption: caption,
        FirestoreConstants.fieldLikes: likes,
        FirestoreConstants.fieldProfileImage: profileImage,
      };
}
