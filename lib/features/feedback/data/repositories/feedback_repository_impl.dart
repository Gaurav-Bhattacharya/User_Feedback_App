import 'package:user_feedback_app/core/error/exception.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecases.dart';
import '../../domain/entities/feedback_entity.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../datasources/feedback_local_datasource.dart';
import '../models/feedback_model.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._localDataSource);
  final FeedbackLocalDataSource _localDataSource;

  @override
  Future<Result<void>> saveFeedback(FeedbackEntity feedback) async {
    try {
      await _localDataSource.saveFeedback(FeedbackModel.fromEntity(feedback));
      return const Success<void>(null);
    } on LocalDatabaseException catch (e) {
      return Error<void>(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Result<List<FeedbackEntity>>> getAllFeedback() async {
    try {
      final List<FeedbackModel> result = await _localDataSource.getAllFeedback();
      return Success<List<FeedbackEntity>>(result);
    } on LocalDatabaseException catch (e) {
      return Error<List<FeedbackEntity>>(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Result<int>> getFeedbackCount() async {
    try {
      final int count = await _localDataSource.getFeedbackCount();
      return Success<int>(count);
    } on LocalDatabaseException catch (e) {
      return Error<int>(DatabaseFailure(e.message));
    }
  }
}