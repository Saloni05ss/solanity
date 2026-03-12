import 'package:local_auth/local_auth.dart';

class TwoStepService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  // Check if device supports biometrics/PIN
  Future<bool> isDeviceSupported() async {
    return await _localAuth.isDeviceSupported();
  }

  // Check if biometrics are enrolled
  Future<bool> canAuthenticate() async {
    return await _localAuth.canCheckBiometrics ||
        await _localAuth.isDeviceSupported();
  }

  // Authenticate using device lock (fingerprint/PIN/face)
  Future<bool> authenticate() async {
    try {
      final isAvailable = await canAuthenticate();
      if (!isAvailable) return true; // skip if device doesn't support it

      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to open Solanity',
        biometricOnly: false,
      );
    } catch (e) {
      return false;
    }
  }
}
