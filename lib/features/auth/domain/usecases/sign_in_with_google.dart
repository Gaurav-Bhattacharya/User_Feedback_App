import 'package:user_feedback_app/features/auth/domain/entities/owner_entity.dart';
import 'package:user_feedback_app/features/auth/domain/repositories/auth_repository.dart';
import '../../../../../../core/usecases/usecases.dart';


class SignInWithGoogle implements UseCase<OwnerEntity, NoParams> {
  const SignInWithGoogle(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<OwnerEntity>> call(NoParams params) =>
      _repository.signInWithGoogle();
}