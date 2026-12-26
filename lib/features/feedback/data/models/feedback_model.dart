import '../../domain/entities/feedback_entity.dart';
import 'media_attachment_model.dart';

class FeedbackModel extends FeedbackEntity {
  const FeedbackModel({
    required super.id,
    required super.ownerUid,
    required super.userName,
    required super.userEmail,
    required super.userContact,
    required super.issueTitle,
    required super.issueDescription,
    required super.userDevice,
    required super.createdAt,
    super.media,
    super.ownerDisplayName,
    super.ownerEmail,
  });

  factory FeedbackModel.fromEntity(FeedbackEntity entity) => FeedbackModel(
        id: entity.id,
        ownerUid: entity.ownerUid,
        userName: entity.userName,
        userEmail: entity.userEmail,
        userContact: entity.userContact,
        issueTitle: entity.issueTitle,
        issueDescription: entity.issueDescription,
        userDevice: entity.userDevice,
        createdAt: entity.createdAt,
        media: entity.media.map(MediaAttachmentModel.fromEntity).toList(),
        ownerDisplayName: entity.ownerDisplayName,
        ownerEmail: entity.ownerEmail,
      );

  factory FeedbackModel.fromDbMap(
    Map<String, dynamic> map,
    List<MediaAttachmentModel> mediaItems,
  ) =>
      FeedbackModel(
        id: map['id'] as String,
        ownerUid: map['owner_uid'] as String,
        userName: map['user_name'] as String,
        userEmail: map['user_email'] as String,
        userContact: map['user_contact'] as String,
        issueTitle: map['issue_title'] as String,
        issueDescription: map['issue_description'] as String,
        userDevice: map['user_device'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        media: mediaItems,
        ownerDisplayName: map['owner_display_name'] as String?,
        ownerEmail: map['owner_email'] as String?,
      );

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'owner_uid': ownerUid,
        'user_name': userName,
        'user_email': userEmail,
        'user_contact': userContact,
        'issue_title': issueTitle,
        'issue_description': issueDescription,
        'user_device': userDevice,
        'created_at': createdAt.toIso8601String(),
      };
}