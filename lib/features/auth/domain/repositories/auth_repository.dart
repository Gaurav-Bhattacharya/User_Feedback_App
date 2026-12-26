import '../../../../core/usecases/usecases.dart';
import '../entities/owner_entity.dart';

abstract interface class AuthRepository {
  Future<Result<OwnerEntity>> signInWithGoogle();
  Future<Result<void>> signOut();
  Future<Result<OwnerEntity?>> getCurrentOwner();
}