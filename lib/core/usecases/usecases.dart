

import '../error/failures.dart';

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}

abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);

}

final class NoParams {
  const NoParams();
}