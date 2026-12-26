import '../../../../core/usecases/usecases.dart';
import '../entities/feedback_entity.dart';
import '../repositories/feedback_repository.dart';

class GetAllFeedback implements UseCase<List<FeedbackEntity>, NoParams> {
  const GetAllFeedback(this._repository);
  final FeedbackRepository _repository;

  @override
  Future<Result<List<FeedbackEntity>>> call(NoParams params) =>
      _repository.getAllFeedback();
}