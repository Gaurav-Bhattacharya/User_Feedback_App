import 'package:equatable/equatable.dart';

import 'media_attachment_entity.dart';

class FeedbackEntity extends Equatable {
  const FeedbackEntity({
    required this.id,
    required this.ownerUid,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.issueTitle,
    required this.issueDescription,
    required this.userDevice,
    required this.createdAt,
    this.media = const [],
    this.ownerDisplayName,
    this.ownerEmail,
  });

  final String id;
  final String ownerUid;
  final String userName;
  final String userEmail;
  final String userContact;
  final String issueTitle;
  final String issueDescription;
  final String userDevice;
  final DateTime createdAt;
  final List<MediaAttachmentEntity> media;
  final String? ownerDisplayName;
  final String? ownerEmail;

  @override
  List<Object?> get props => [
        id,
        ownerUid,
        userName,
        userEmail,
        userContact,
        issueTitle,
        issueDescription,
        userDevice,
        createdAt,
        media,
        ownerDisplayName,
        ownerEmail,
      ];
}