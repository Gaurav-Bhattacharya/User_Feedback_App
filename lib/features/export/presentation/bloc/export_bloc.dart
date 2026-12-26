import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/security/biometric_service.dart';
import '../../../../core/usecases/usecases.dart';
import '../../../feedback/domain/repositories/feedback_repository.dart';
import '../../data/datasources/csv_export_datasource.dart';
import '../../domain/usecases/export_feedback_csv.dart';

part 'export_event.dart';
part 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({
    required FeedbackRepository feedbackRepository,
    required BiometricService biometricService,
    required ExportFeedbackCsv exportFeedbackCsv,
  })  : _feedbackRepository = feedbackRepository,
        _biometricService = biometricService,
        _exportFeedbackCsv = exportFeedbackCsv,
        super(const ExportState()) {
    on<ExportCountRequested>(_onCountRequested);
    on<ExportCsvRequested>(_onCsvRequested);
  }

  final FeedbackRepository _feedbackRepository;
  final BiometricService _biometricService;
  final ExportFeedbackCsv _exportFeedbackCsv;

  Future<void> _onCountRequested(
    ExportCountRequested event,
    Emitter<ExportState> emit,
  ) async {
    emit(state.copyWith(status: ExportStatus.loadingCount, clearError: true));
    final Result<int> countResult =
        await _feedbackRepository.getFeedbackCount();
    switch (countResult) {
      case Success<int>(data: final count):
        emit(state.copyWith(status: ExportStatus.ready, entryCount: count));
      case Error<int>(failure: final failure):
        emit(
          state.copyWith(
            status: ExportStatus.failure,
            errorMessage: failure.message,
          ),
        );
    }
  }

  Future<void> _onCsvRequested(
    ExportCsvRequested event,
    Emitter<ExportState> emit,
  ) async {
    if (state.entryCount == 0) {
      emit(
        state.copyWith(
          status: ExportStatus.failure,
          errorMessage: 'Collect at least one feedback entry before exporting.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ExportStatus.authenticating,
        clearError: true,
      ),
    );

    final Result<bool> authResult = await _biometricService.authenticateOwner(
      reason: 'Verify owner identity to export feedback CSV',
    );

    switch (authResult) {
      case Error<bool>(failure: final failure):
        emit(
          state.copyWith(
            status: ExportStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      case Success<bool>():
        break;
    }

    emit(state.copyWith(status: ExportStatus.exporting));

    final Result<ExportFileResult> exportResult =
        await _exportFeedbackCsv(const NoParams());

    switch (exportResult) {
      case Success<ExportFileResult>(data: final fileResult):
        emit(
          state.copyWith(
            status: ExportStatus.success,
            result: fileResult,
          ),
        );
      case Error<ExportFileResult>(failure: final failure):
        emit(
          state.copyWith(
            status: ExportStatus.failure,
            errorMessage: failure.message,
          ),
        );
    }
  }
}