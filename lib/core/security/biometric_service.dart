import 'package:local_auth/local_auth.dart';

import '../error/failures.dart';
import '../usecases/usecases.dart';

class BiometricService {
  BiometricService(this._auth);
  final LocalAuthentication _auth;

  Future<Result<bool>> authenticateOwner({
    required String reason,
  }) async {
    try {
      final bool isSupported = await _auth.isDeviceSupported();
      final bool canCheckBiometrics = await _auth.canCheckBiometrics;

      if (!isSupported && !canCheckBiometrics) {
        return const Error<bool>(
          BiometricFailure(
            'No screen lock or biometric authentication is set up on this device.',
          ),
        );
      }

      final bool authenticated = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );

      if (!authenticated) {
        return const Error<bool>(
          BiometricFailure('Authentication was cancelled.'),
        );
      }

      return const Success<bool>(true);
    } on LocalAuthException catch (e) {
      return Error<bool>(BiometricFailure(_mapExceptionCode(e)));
    } catch (e) {
      return Error<bool>(BiometricFailure('Authentication error: $e'));
    }
  }

  String _mapExceptionCode(LocalAuthException exception) {
    switch (exception.code) {
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
        return 'Authentication was cancelled.';
      case LocalAuthExceptionCode.timeout:
        return 'Authentication timed out. Please try again.';
      case LocalAuthExceptionCode.noCredentialsSet:
        return 'Set a device PIN, pattern, or fingerprint in Settings first.';
      case LocalAuthExceptionCode.noBiometricsEnrolled:
        return 'No biometrics enrolled. Use your device lock credential or enroll a fingerprint.';
      case LocalAuthExceptionCode.noBiometricHardware:
        return 'This device has no biometric sensor. Use your device PIN/password.';
      case LocalAuthExceptionCode.temporaryLockout:
        return 'Too many failed attempts. Wait a moment and try again.';
      case LocalAuthExceptionCode.biometricLockout:
        return 'Biometrics locked. Unlock once with your device PIN/password.';
      case LocalAuthExceptionCode.authInProgress:
        return 'An authentication prompt is already open.';
      case LocalAuthExceptionCode.uiUnavailable:
        return 'Authentication prompt could not be displayed right now.';
      default:
        return exception.description ?? 'Authentication failed.';
    }
  }
}