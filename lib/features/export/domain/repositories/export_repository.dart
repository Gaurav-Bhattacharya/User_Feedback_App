import '../../../../core/usecases/usecases.dart';
import '../../data/datasources/csv_export_datasource.dart';

abstract interface class ExportRepository {
  Future<Result<ExportFileResult>> exportAllFeedbackCsv();
}