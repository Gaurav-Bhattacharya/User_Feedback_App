part of 'feedback_form_bloc.dart';

enum FeedbackFormStatus { initial, submitting, success, failure }

class FeedbackFormState extends Equatable {
  const FeedbackFormState({
    this.userName = '',
    this.userEmail = '',
    this.userContact = '',
    this.issueTitle = '',
    this.issueDescription = '',
    this.userDevice = '',
    this.attachments = const [],
    this.status = FeedbackFormStatus.initial,
    this.errorMessage,
  });

  final String userName;
  final String userEmail;
  final String userContact;
  final String issueTitle;
  final String issueDescription;
  final String userDevice;
  final List<MediaAttachmentEntity> attachments;
  final FeedbackFormStatus status;
  final String? errorMessage;

  FeedbackFormState copyWith({
    String? userName,
    String? userEmail,
    String? userContact,
    String? issueTitle,
    String? issueDescription,
    String? userDevice,
    List<MediaAttachmentEntity>? attachments,
    FeedbackFormStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) =>
      FeedbackFormState(
        userName: userName ?? this.userName,
        userEmail: userEmail ?? this.userEmail,
        userContact: userContact ?? this.userContact,
        issueTitle: issueTitle ?? this.issueTitle,
        issueDescription: issueDescription ?? this.issueDescription,
        userDevice: userDevice ?? this.userDevice,
        attachments: attachments ?? this.attachments,
        status: status ?? this.status,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [
        userName,
        userEmail,
        userContact,
        issueTitle,
        issueDescription,
        userDevice,
        attachments,
        status,
        errorMessage,
      ];
}