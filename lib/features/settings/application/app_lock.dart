import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../data/device_lock.dart';
import '../data/settings_repository.dart';
import 'settings_providers.dart';

/// How long MyDay can be in the background before it locks again. A short
/// trip to the camera, photo picker or share sheet doesn't lock it.
const lockAfterAway = Duration(minutes: 1);

/// The phone's Face ID, fingerprint or passcode check. Faked in tests.
final deviceLockProvider = Provider<DeviceLock>((ref) => LocalAuthDeviceLock());

/// Whether app lock is on (it's off unless the person turns it on).
final appLockEnabledProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(SettingsRepository.appLockKey)
      .map((v) => v == 'true'),
);

/// Whether app lock is on, read once. Used in main before the first frame.
Future<bool> appLockIsOn(SettingsRepository settings) async =>
    await settings.get(SettingsRepository.appLockKey) == 'true';

/// [locked]: the lock screen is up. [covered]: MyDay is leaving the screen,
/// so a plain cover hides the pages from the app switcher.
typedef AppLockState = ({bool locked, bool covered});

final appLockProvider = NotifierProvider<AppLock, AppLockState>(AppLock.new);

/// Locks MyDay at start (main calls [lock]) and when it comes back after
/// [lockAfterAway] or more, while app lock is on.
class AppLock extends Notifier<AppLockState> {
  var _enabled = false;
  var _checking = false;
  DateTime? _leftAt;

  @override
  AppLockState build() {
    ref.listen(appLockEnabledProvider, (_, next) {
      if (next case AsyncData(:final value)) {
        _enabled = value;
        if (!value) state = (locked: false, covered: false);
      }
    }, fireImmediately: true);
    final lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    ref.onDispose(lifecycle.dispose);
    return (locked: false, covered: false);
  }

  /// Shows the lock screen. Only called while app lock is on.
  void lock() {
    _enabled = true;
    state = (locked: true, covered: false);
  }

  void _onLifecycle(AppLifecycleState next) {
    // The phone's own unlock prompt also sends MyDay to the background for
    // a moment; that mustn't count as leaving.
    if (!_enabled || _checking) {
      if (next == AppLifecycleState.resumed && state.covered) {
        state = (locked: state.locked, covered: false);
      }
      return;
    }
    final now = ref.read(clockProvider)();
    switch (next) {
      case AppLifecycleState.resumed:
        final left = _leftAt;
        _leftAt = null;
        final wasAway = left != null && now.difference(left) >= lockAfterAway;
        state = (locked: state.locked || wasAway, covered: false);
      case AppLifecycleState.inactive:
        state = (locked: state.locked, covered: true);
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _leftAt ??= now;
        state = (locked: state.locked, covered: true);
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Asks the phone to check it's its owner, and opens MyDay if so. If the
  /// phone no longer has any lock set up, the app lock can't work and the
  /// diary opens.
  Future<UnlockResult> unlock({required String reason}) async {
    final result = await _check(reason);
    if (result case UnlockResult.unlocked || UnlockResult.notSetUp) {
      state = (locked: false, covered: false);
    }
    return result;
  }

  /// Turns app lock on or off, after the phone's check, so nobody can turn it
  /// off but the owner, and nobody turns it on without a way to unlock.
  Future<UnlockResult> setEnabled({required bool on, required String reason}) async {
    if (on && !await ref.read(deviceLockProvider).isAvailable()) return UnlockResult.notSetUp;
    final result = await _check(reason);
    final allowed = result == UnlockResult.unlocked || (!on && result == UnlockResult.notSetUp);
    if (allowed) {
      _enabled = on;
      await ref.read(settingsRepositoryProvider).set(SettingsRepository.appLockKey, '$on');
    }
    return allowed ? UnlockResult.unlocked : result;
  }

  Future<UnlockResult> _check(String reason) async {
    if (_checking) return UnlockResult.cancelled;
    _checking = true;
    try {
      return await ref.read(deviceLockProvider).unlock(reason: reason);
    } finally {
      _checking = false;
      _leftAt = null;
    }
  }
}
