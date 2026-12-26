import '../../../../core/usecases/usecases.dart';
import '../entities/feedback_entity.dart';

abstract interface class FeedbackRepository {
  Future<Result<void>> saveFeedback(FeedbackEntity feedback);
  Future<Result<List<FeedbackEntity>>> getAllFeedback();
  Future<Result<int>> getFeedbackCount();
}