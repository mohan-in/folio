import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Result of a local biometric or device-credential authentication attempt.
class BiometricAuthResult {
  final bool authenticated;
  final String? errorMessage;

  const BiometricAuthResult({
    required this.authenticated,
    this.errorMessage,
  });
}

/// Handles device biometric / lock-screen authentication at app startup.
class BiometricAuthService {
  final LocalAuthentication _auth;

  BiometricAuthService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  Future<BiometricAuthResult> authenticate() async {
    try {
      final isSupported =
          await _auth.isDeviceSupported() || await _auth.canCheckBiometrics;
      if (!isSupported) {
        return const BiometricAuthResult(authenticated: true);
      }

      final didAuthenticate = await _auth.authenticate(
        localizedReason: 'Authenticate to open Folio',
        persistAcrossBackgrounding: true,
      );

      if (didAuthenticate) {
        return const BiometricAuthResult(authenticated: true);
      }
      return const BiometricAuthResult(
        authenticated: false,
        errorMessage: 'Authentication cancelled. Tap Unlock to try again.',
      );
    } on LocalAuthException catch (e) {
      return BiometricAuthResult(
        authenticated: false,
        errorMessage: e.description ?? 'Biometric authentication failed.',
      );
    } on PlatformException catch (e) {
      return BiometricAuthResult(
        authenticated: false,
        errorMessage: e.message ?? 'Biometric authentication unavailable.',
      );
    } catch (_) {
      return const BiometricAuthResult(
        authenticated: false,
        errorMessage: 'Authentication failed. Please try again.',
      );
    }
  }
}
