import 'package:user_feedback_app/core/error/exception.dart';
import 'package:user_feedback_app/core/usecases/usecases.dart';

import '../../../../core/database/app_database_service.dart';

import '../../../../core/error/failures.dart';

import '../../domain/entities/owner_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/owner_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._databaseService,
  });

  final AuthRemoteDataSource _remoteDataSource;
  final AppDatabaseService _databaseService;

  @override
  Future<Result<OwnerEntity>> signInWithGoogle() async {
    try {
      final OwnerModel owner = await _remoteDataSource.signInWithGoogle();
      await _databaseService.upsertOwner(owner.toDbMap());
      return Success<OwnerEntity>(owner);
    } on AuthException catch (e) {
      return Error<OwnerEntity>(AuthFailure(e.message));
    } on LocalDatabaseException catch (e) {
      return Error<OwnerEntity>(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const Success<void>(null);
    } on AuthException catch (e) {
      return Error<void>(AuthFailure(e.message));
    }
  }

  @override
  Future<Result<OwnerEntity?>> getCurrentOwner() async {
    try {
      final OwnerModel? owner = _remoteDataSource.getCurrentOwner();
      if (owner != null) {
        await _databaseService.upsertOwner(owner.toDbMap());
      }
      return Success<OwnerEntity?>(owner);
    } on LocalDatabaseException catch (e) {
      return Error<OwnerEntity?>(DatabaseFailure(e.message));
    }
  }
}