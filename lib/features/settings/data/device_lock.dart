import 'package:local_auth/local_auth.dart';

/// How an unlock attempt ended.
enum UnlockResult {
  unlocked,

  /// The person closed the prompt, or the phone stopped it (for example the
  /// app went to the background). Try again.
  cancelled,

  /// The phone has no Face ID, fingerprint or passcode set up.
  notSetUp,

  /// Too many tries; the phone asks to wait or to unlock the phone first.
  lockedOut,

  /// Anything else that went wrong.
  failed,
}

/// The phone's own lock: Face ID, fingerprint, or the device passcode.
abstract interface class DeviceLock {
  /// True when the phone has a way to check it's its owner.
  Future<bool> isAvailable();

  /// Shows the phone's prompt with [reason] on it.
  Future<UnlockResult> unlock({required String reason});
}

/// [DeviceLock] backed by the local_auth plugin.
class LocalAuthDeviceLock implements DeviceLock {
  LocalAuthDeviceLock([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<UnlockResult> unlock({required String reason}) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Face ID or fingerprint, falling back to the phone's passcode.
        biometricOnly: false,
        // No extra "Confirm" tap after face unlock on Android.
        sensitiveTransaction: false,
      );
      return ok ? UnlockResult.unlocked : UnlockResult.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.authInProgress => UnlockResult.cancelled,
        LocalAuthExceptionCode.noCredentialsSet => UnlockResult.notSetUp,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => UnlockResult.lockedOut,
        _ => UnlockResult.failed,
      };
    } catch (_) {
      return UnlockResult.failed;
    }
  }
}
