import 'package:equatable/equatable.dart';

enum MediaType { image, video }

class MediaAttachmentEntity extends Equatable {
  const MediaAttachmentEntity({
    required this.id,
    required this.type,
    required this.fileName,
    required this.mediaStoreUri,
    required this.displayPath,
  });

  final String id;
  final MediaType type;
  final String fileName;
  final String mediaStoreUri;
  final String displayPath;

  @override
  List<Object?> get props => [id, type, fileName, mediaStoreUri, displayPath];
}