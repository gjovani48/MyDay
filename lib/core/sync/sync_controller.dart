import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/application/account_providers.dart';
import '../../features/account/data/auth_service.dart';
import '../../features/entries/application/entries_providers.dart';
import '../../features/settings/application/settings_providers.dart';
import '../../features/settings/data/settings_repository.dart';
import '../firebase/firebase_ready.dart';
import '../utils/clock.dart';
import 'cloud_store.dart';
import 'firestore_cloud_store.dart';
import 'sync_service.dart';

/// The cloud diary, or null when Firebase didn't start.
final cloudStoreProvider = Provider<CloudStore?>(
  (ref) =>
      ref.watch(firebaseReadyProvider) ? FirestoreCloudStore(FirebaseFirestore.instance) : null,
);

final syncServiceProvider = Provider<SyncService?>((ref) {
  final cloud = ref.watch(cloudStoreProvider);
  if (cloud == null) return null;
  return SyncService(
    entries: ref.watch(entryRepositoryProvider),
    profile: ref.watch(profileRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    cloud: cloud,
    clock: ref.watch(clockProvider),
  );
});

enum SyncPhase {
  idle,
  running,

  /// The last run failed (usually no connection); another is scheduled.
  failed,
}

/// Runs backups in the background: after signing in, at app start, 5 seconds
/// after the last edit, and when the app comes back to the screen. Failed
/// runs are retried after 30 s, 2 min, 10 min, 30 min, then every hour.
/// Read once in main so it starts with the app.
final syncControllerProvider = NotifierProvider<SyncController, SyncPhase>(SyncController.new);

class SyncController extends Notifier<SyncPhase> {
  static const editDelay = Duration(seconds: 5);
  static const retryDelays = [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 10),
    Duration(minutes: 30),
    Duration(hours: 1),
  ];

  Account? _account;
  Timer? _editTimer;
  Timer? _retryTimer;
  var _latestQueued = 0;
  var _failures = 0;
  var _running = false;
  var _again = false;
  var _paused = false;
  Completer<void>? _runDone;

  /// Serialises account changes so a quick sign-out and in can't overlap.
  Future<void> _accountWork = Future.value();

  @override
  SyncPhase build() {
    final sync = ref.watch(syncServiceProvider);
    if (sync == null) return SyncPhase.idle;

    ref.listen(accountProvider, (_, next) {
      if (next case AsyncData(:final value)) {
        _accountWork = _accountWork.then((_) => _onAccount(sync, value));
      }
    }, fireImmediately: true);

    final edits = ref.watch(entryRepositoryProvider).queue.watchLatest().listen((latest) {
      final isNew = latest > _latestQueued;
      _latestQueued = latest;
      if (isNew && _account != null) {
        _editTimer?.cancel();
        _editTimer = Timer(editDelay, () => _runIfAuto());
      }
    });
    final lifecycle = AppLifecycleListener(onResume: _runIfAuto);
    ref.onDispose(() {
      edits.cancel();
      lifecycle.dispose();
      _editTimer?.cancel();
      _retryTimer?.cancel();
    });
    return SyncPhase.idle;
  }

  Future<void> _onAccount(SyncService sync, Account? account) async {
    final previous = await ref.read(profileRepositoryProvider).get();
    _account = account;
    if (account == null) {
      _editTimer?.cancel();
      _retryTimer?.cancel();
      _failures = 0;
      if (previous != null) await sync.signedOut();
      state = SyncPhase.idle;
      return;
    }
    if (previous?.uid != account.uid) {
      // Just signed in on this phone: upload its pages, download the rest.
      await sync.signedIn(account);
      await _offerName(account);
      await backUpNow();
    } else {
      await ref.read(profileRepositoryProvider).save(account);
      await _runIfAuto();
    }
  }

  /// Uses the Google first name for greetings if the person hasn't typed one.
  Future<void> _offerName(Account account) async {
    final settings = ref.read(settingsRepositoryProvider);
    final first = account.displayName?.trim().split(RegExp(r'\s+')).first ?? '';
    final current = await settings.get(SettingsRepository.displayNameKey) ?? '';
    if (first.isNotEmpty && current.trim().isEmpty) {
      await settings.set(SettingsRepository.displayNameKey, first);
    }
  }

  Future<void> _runIfAuto() async {
    // Read from the database, not autoBackupProvider: a stream provider that
    // no screen is watching is paused, and waiting on it never ends.
    final setting = await ref
        .read(settingsRepositoryProvider)
        .get(SettingsRepository.autoBackupKey);
    if (setting != 'false') await backUpNow();
  }

  /// Backs up now ("Back up now", or after signing in). Does nothing when
  /// signed out.
  Future<void> backUpNow() async {
    final sync = ref.read(syncServiceProvider);
    final account = _account;
    if (sync == null || account == null || _paused) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    _runDone = Completer<void>();
    _editTimer?.cancel();
    _retryTimer?.cancel();
    state = SyncPhase.running;
    var ok = false;
    try {
      await sync.run(account);
      ok = true;
      _failures = 0;
      if (_account == account) state = SyncPhase.idle;
    } catch (_) {
      // No page text in logs: the error isn't printed.
      final delay = retryDelays[_failures.clamp(0, retryDelays.length - 1)];
      _failures++;
      if (_account == account) {
        state = SyncPhase.failed;
        _retryTimer = Timer(delay, backUpNow);
      }
    } finally {
      _running = false;
      _runDone?.complete();
    }
    if (ok && _again) {
      _again = false;
      await backUpNow();
    }
  }

  /// Runs [work] with backups stopped, once any backup on its way has
  /// finished, so nothing is uploaded while the cloud copy is deleted.
  Future<T> withBackupsPaused<T>(Future<T> Function() work) async {
    _paused = true;
    _editTimer?.cancel();
    _retryTimer?.cancel();
    try {
      while (_running) {
        await _runDone?.future;
      }
      return await work();
    } finally {
      _paused = false;
    }
  }
}
