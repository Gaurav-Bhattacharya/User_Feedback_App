import '../../../../core/error/exception.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecases.dart';
import '../../../feedback/domain/entities/feedback_entity.dart';
import '../../../feedback/domain/repositories/feedback_repository.dart';
import '../../domain/repositories/export_repository.dart';
import '../datasources/csv_export_datasource.dart';

class ExportRepositoryImpl implements ExportRepository {
  ExportRepositoryImpl({
    required FeedbackRepository feedbackRepository,
    required CsvExportDataSource csvExportDataSource,
  })  : _feedbackRepository = feedbackRepository,
        _csvExportDataSource = csvExportDataSource;

  final FeedbackRepository _feedbackRepository;
  final CsvExportDataSource _csvExportDataSource;

  @override
  Future<Result<ExportFileResult>> exportAllFeedbackCsv() async {
    final Result<List<FeedbackEntity>> feedbackResult =
        await _feedbackRepository.getAllFeedback();

    switch (feedbackResult) {
      case Error<List<FeedbackEntity>>(failure: final failure):
        return Error<ExportFileResult>(failure);
      case Success<List<FeedbackEntity>>(data: final entries):
        if (entries.isEmpty) {
          return const Error<ExportFileResult>(
            ValidationFailure('No feedback entries found to export yet.'),
          );
        }
        try {
          final ExportFileResult fileResult =
              await _csvExportDataSource.exportToCsv(entries);
          return Success<ExportFileResult>(fileResult);
        } on StorageException catch (e) {
          return Error<ExportFileResult>(StorageFailure(e.message));
        }
    }
  }
}