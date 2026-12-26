import '../../domain/entities/media_attachment_entity.dart';

class MediaAttachmentModel extends MediaAttachmentEntity {
  const MediaAttachmentModel({
    required super.id,
    required super.type,
    required super.fileName,
    required super.mediaStoreUri,
    required super.displayPath,
  });

  factory MediaAttachmentModel.fromEntity(MediaAttachmentEntity entity) =>
      MediaAttachmentModel(
        id: entity.id,
        type: entity.type,
        fileName: entity.fileName,
        mediaStoreUri: entity.mediaStoreUri,
        displayPath: entity.displayPath,
      );

  factory MediaAttachmentModel.fromDbMap(Map<String, dynamic> map) =>
      MediaAttachmentModel(
        id: map['id'] as String,
        type: (map['media_type'] as String) == 'video'
            ? MediaType.video
            : MediaType.image,
        fileName: map['file_name'] as String,
        mediaStoreUri: map['media_store_uri'] as String,
        displayPath: map['display_path'] as String,
      );

  Map<String, dynamic> toDbMap(String feedbackId) => {
        'id': id,
        'feedback_id': feedbackId,
        'media_type': type == MediaType.video ? 'video' : 'image',
        'file_name': fileName,
        'media_store_uri': mediaStoreUri,
        'display_path': displayPath,
      };
}