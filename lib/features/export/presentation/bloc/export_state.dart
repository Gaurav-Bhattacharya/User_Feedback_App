part of 'export_bloc.dart';

enum ExportStatus {
  initial,
  loadingCount,
  ready,
  authenticating,
  exporting,
  success,
  failure,
}

class ExportState extends Equatable {
  const ExportState({
    this.status = ExportStatus.initial,
    this.entryCount = 0,
    this.result,
    this.errorMessage,
  });

  final ExportStatus status;
  final int entryCount;
  final ExportFileResult? result;
  final String? errorMessage;

  ExportState copyWith({
    ExportStatus? status,
    int? entryCount,
    ExportFileResult? result,
    String? errorMessage,
    bool clearError = false,
  }) =>
      ExportState(
        status: status ?? this.status,
        entryCount: entryCount ?? this.entryCount,
        result: result ?? this.result,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, entryCount, result, errorMessage];
}