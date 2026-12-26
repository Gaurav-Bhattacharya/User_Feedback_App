import 'package:user_feedback_app/core/usecases/usecases.dart';

import '../entities/owner_entity.dart';
import '../repositories/auth_repository.dart';

class GetCurrentOwner implements UseCase<OwnerEntity?, NoParams> {
  const GetCurrentOwner(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<OwnerEntity?>> call(NoParams params) =>
      _repository.getCurrentOwner();
}