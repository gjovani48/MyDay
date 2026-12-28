import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/application/settings_providers.dart';
import '../../features/settings/data/settings_repository.dart';

/// Where crash reports go: Firebase Crashlytics in the app, nowhere in tests
/// and when Firebase didn't start.
///
/// A report says what kind of error happened and where in MyDay's code, and
/// nothing else: never the error's message, which can quote page text, and
/// never who the person is.
abstract interface class CrashReporter {
  Future<void> setEnabled(bool on);

  /// Sends one report. [library] is the part of Flutter that caught it, such
  /// as "widgets library".
  Future<void> record(Object error, StackTrace? stack, {required bool fatal, String? library});
}

/// Sends nothing.
class NoCrashReporter implements CrashReporter {
  const NoCrashReporter();

  @override
  Future<void> setEnabled(bool on) async {}

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    required bool fatal,
    String? library,
  }) async {}
}

class CrashlyticsReporter implements CrashReporter {
  CrashlyticsReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;
  var _enabled = false;

  @override
  Future<void> setEnabled(bool on) async {
    // Debug builds are for working on MyDay; only real use is reported.
    _enabled = on && !kDebugMode;
    await _crashlytics.setCrashlyticsCollectionEnabled(_enabled);
    // Native crashes caught while reports were off wait on the phone; drop
    // them so they're never sent later.
    if (!_enabled) await _crashlytics.deleteUnsentReports();
  }

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    required bool fatal,
    String? library,
  }) async {
    if (!_enabled) return;
    await _crashlytics.recordError(
      crashSummary(error),
      stack,
      reason: library,
      printDetails: false,
      fatal: fatal,
    );
  }
}

/// What a report says about [error]: only its type, like "RangeError".
/// Messages are left out because they can hold page text (a FormatException
/// quotes the text it couldn't read; a layout error describes the widget,
/// words included). The stack trace still shows where it happened.
String crashSummary(Object error) => error.runtimeType.toString();

final crashReporterProvider = Provider<CrashReporter>((ref) => const NoCrashReporter());

/// Whether crash reports are sent. On unless the person turns them off.
final crashReportsEnabledProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(SettingsRepository.crashReportsKey)
      .map((v) => v != 'false'),
);

/// Whether crash reports are on, read once. Used in main at start.
Future<bool> crashReportsAreOn(SettingsRepository settings) async =>
    await settings.get(SettingsRepository.crashReportsKey) != 'false';

/// Saves the person's choice and tells Crashlytics at once.
Future<void> setCrashReports(Ref ref, bool on) async {
  await ref.read(settingsRepositoryProvider).set(SettingsRepository.crashReportsKey, '$on');
  await ref.read(crashReporterProvider).setEnabled(on);
}

final crashReportsActionsProvider = Provider(
  (ref) =>
      (bool on) => setCrashReports(ref, on),
);

/// Sends errors Flutter catches, and errors nothing caught, to [reporter].
void reportErrorsTo(CrashReporter reporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    // Silent errors are expected ones, like a photo file that's gone.
    if (details.silent) return;
    unawaited(
      reporter.record(details.exception, details.stack, fatal: false, library: details.library),
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(reporter.record(error, stack, fatal: true));
    return true;
  };
}
