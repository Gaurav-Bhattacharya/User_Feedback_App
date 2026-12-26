import '../../../../core/usecases/usecases.dart';
import '../entities/feedback_entity.dart';
import '../repositories/feedback_repository.dart';

class SaveFeedback implements UseCase<void, FeedbackEntity> {
  const SaveFeedback(this._repository);
  final FeedbackRepository _repository;

  @override
  Future<Result<void>> call(FeedbackEntity params) =>
      _repository.saveFeedback(params);
}