import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecases.dart';
import '../../domain/entities/owner_entity.dart';
import '../../domain/usecases/get_current_owner.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._getCurrentOwner,
    required this._signInWithGoogle,
    required this._signOut,
  })  : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthGoogleSignInRequested>(_onGoogleSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  final GetCurrentOwner _getCurrentOwner;
  final SignInWithGoogle _signInWithGoogle;
  final SignOut _signOut;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final Result<OwnerEntity?> result = await _getCurrentOwner(const NoParams());
    switch (result) {
      case Success<OwnerEntity?>(data: final OwnerEntity owner):
        emit(AuthAuthenticated(owner));
      case Success<OwnerEntity?>(data: null):
        emit(const AuthUnauthenticated());
      case Error<OwnerEntity?>(failure: final failure):
        emit(AuthError(failure.message));
    }
  }

  Future<void> _onGoogleSignInRequested(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final Result<OwnerEntity> result = await _signInWithGoogle(const NoParams());
    switch (result) {
      case Success<OwnerEntity>(data: final owner):
        emit(AuthAuthenticated(owner));
      case Error<OwnerEntity>(failure: final failure):
        emit(AuthError(failure.message));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final Result<void> result = await _signOut(const NoParams());
    switch (result) {
      case Success<void>():
        emit(const AuthUnauthenticated());
      case Error<void>(failure: final failure):
        emit(AuthError(failure.message));
    }
  }
}