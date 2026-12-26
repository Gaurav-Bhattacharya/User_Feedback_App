part of 'feedback_form_bloc.dart';

sealed class FeedbackFormEvent extends Equatable {
  const FeedbackFormEvent();

  @override
  List<Object?> get props => [];
}

final class FeedbackDeviceInfoRequested extends FeedbackFormEvent {
  const FeedbackDeviceInfoRequested();
}

final class FeedbackUserDetailsUpdated extends FeedbackFormEvent {
  const FeedbackUserDetailsUpdated({
    required this.name,
    required this.email,
    required this.contact,
  });

  final String name;
  final String email;
  final String contact;

  @override
  List<Object?> get props => [name, email, contact];
}

final class FeedbackBugDetailsUpdated extends FeedbackFormEvent {
  const FeedbackBugDetailsUpdated({
    required this.title,
    required this.description,
    required this.device,
  });

  final String title;
  final String description;
  final String device;

  @override
  List<Object?> get props => [title, description, device];
}

final class FeedbackMediaAdded extends FeedbackFormEvent {
  const FeedbackMediaAdded(this.attachment);
  final MediaAttachmentEntity attachment;

  @override
  List<Object?> get props => [attachment];
}

final class FeedbackMediaRemoved extends FeedbackFormEvent {
  const FeedbackMediaRemoved(this.attachmentId);
  final String attachmentId;

  @override
  List<Object?> get props => [attachmentId];
}

final class FeedbackSubmitted extends FeedbackFormEvent {
  const FeedbackSubmitted({required this.ownerUid});
  final String ownerUid;

  @override
  List<Object?> get props => [ownerUid];
}

final class FeedbackFormReset extends FeedbackFormEvent {
  const FeedbackFormReset();
}