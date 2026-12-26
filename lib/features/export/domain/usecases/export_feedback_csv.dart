import '../../../../core/usecases/usecases.dart';
import '../../data/datasources/csv_export_datasource.dart';
import '../repositories/export_repository.dart';

class ExportFeedbackCsv implements UseCase<ExportFileResult, NoParams> {
  const ExportFeedbackCsv(this._repository);
  final ExportRepository _repository;

  @override
  Future<Result<ExportFileResult>> call(NoParams params) =>
      _repository.exportAllFeedbackCsv();
}