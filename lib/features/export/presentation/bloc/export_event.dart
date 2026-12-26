part of 'export_bloc.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

final class ExportCountRequested extends ExportEvent {
  const ExportCountRequested();
}

final class ExportCsvRequested extends ExportEvent {
  const ExportCsvRequested();
}