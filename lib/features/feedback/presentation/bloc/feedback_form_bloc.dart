import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/usecases/usecases.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/device/device_info_service.dart';
import '../../domain/entities/feedback_entity.dart';
import '../../domain/entities/media_attachment_entity.dart';
import '../../domain/usecases/save_feedback.dart';

part 'feedback_form_event.dart';
part 'feedback_form_state.dart';

class FeedbackFormBloc extends Bloc<FeedbackFormEvent, FeedbackFormState> {
  FeedbackFormBloc({
    required this._saveFeedback,
    required this._deviceInfoService,
    required this._uuid,
  })  : super(const FeedbackFormState()) {
    on<FeedbackDeviceInfoRequested>(_onDeviceInfoRequested);
    on<FeedbackUserDetailsUpdated>(_onUserDetailsUpdated);
    on<FeedbackBugDetailsUpdated>(_onBugDetailsUpdated);
    on<FeedbackMediaAdded>(_onMediaAdded);
    on<FeedbackMediaRemoved>(_onMediaRemoved);
    on<FeedbackSubmitted>(_onSubmitted);
    on<FeedbackFormReset>(_onReset);
  }

  final SaveFeedback _saveFeedback;
  final DeviceInfoService _deviceInfoService;
  final Uuid _uuid;

  Future<void> _onDeviceInfoRequested(
    FeedbackDeviceInfoRequested event,
    Emitter<FeedbackFormState> emit,
  ) async {
    if (state.userDevice.isNotEmpty) return;
    final String summary = await _deviceInfoService.getDeviceSummary();
    emit(state.copyWith(userDevice: summary));
  }

  void _onUserDetailsUpdated(
    FeedbackUserDetailsUpdated event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(
      state.copyWith(
        userName: event.name.trim(),
        userEmail: event.email.trim(),
        userContact: event.contact.trim(),
        clearError: true,
      ),
    );
  }

  void _onBugDetailsUpdated(
    FeedbackBugDetailsUpdated event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(
      state.copyWith(
        issueTitle: event.title.trim(),
        issueDescription: event.description.trim(),
        userDevice: event.device.trim(),
        clearError: true,
      ),
    );
  }

  void _onMediaAdded(
    FeedbackMediaAdded event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(
      state.copyWith(
        attachments: [...state.attachments, event.attachment],
        clearError: true,
      ),
    );
  }

  void _onMediaRemoved(
    FeedbackMediaRemoved event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(
      state.copyWith(
        attachments: state.attachments
            .where((MediaAttachmentEntity a) => a.id != event.attachmentId)
            .toList(),
      ),
    );
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) async {
    emit(
      state.copyWith(
        status: FeedbackFormStatus.submitting,
        clearError: true,
      ),
    );

    final FeedbackEntity entry = FeedbackEntity(
      id: _uuid.v4(),
      ownerUid: event.ownerUid,
      userName: state.userName,
      userEmail: state.userEmail,
      userContact: state.userContact,
      issueTitle: state.issueTitle,
      issueDescription: state.issueDescription,
      userDevice: state.userDevice.isNotEmpty
          ? state.userDevice
          : await _deviceInfoService.getDeviceSummary(),
      createdAt: DateTime.now(),
      media: state.attachments,
    );

    final Result<void> result = await _saveFeedback(entry);
    switch (result) {
      case Success<void>():
        emit(state.copyWith(status: FeedbackFormStatus.success));
      case Error<void>(failure: final failure):
        emit(
          state.copyWith(
            status: FeedbackFormStatus.failure,
            errorMessage: failure.message,
          ),
        );
    }
  }

  void _onReset(
    FeedbackFormReset event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(const FeedbackFormState());
  }
}