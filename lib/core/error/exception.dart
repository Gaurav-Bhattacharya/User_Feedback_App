class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}

class LocalDatabaseException implements Exception {
  const LocalDatabaseException(this.message);
  final String message;
}

class StorageException implements Exception {
  const StorageException(this.message);
  final String message;
}