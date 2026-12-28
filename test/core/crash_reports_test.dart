import 'dart:ui' show ErrorCallback;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/core/crash/crash_reports.dart';
import 'package:myday/core/firebase/firebase_ready.dart';
import 'package:myday/core/sync/sync_controller.dart';
import 'package:myday/features/account/application/account_providers.dart';
import 'package:myday/features/settings/data/settings_repository.dart';

import '../helpers/fake_auth.dart';
import '../helpers/pump_app.dart';
import 'sync/fake_cloud_store.dart';

/// Remembers what would have been sent.
class FakeCrashReporter implements CrashReporter {
  final enabled = <bool>[];
  final reports = <({String summary, bool fatal, String? library})>[];

  @override
  Future<void> setEnabled(bool on) async => enabled.add(on);

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    required bool fatal,
    String? library,
  }) async => reports.add((summary: crashSummary(error), fatal: fatal, library: library));
}

void main() {
  group('a report', () {
    test('names the kind of error, never its message', () {
      const pageText = 'Dear diary, today I told Sam the secret';
      expect(
        crashSummary(const FormatException('Unexpected character', pageText)),
        'FormatException',
      );
      expect(crashSummary(StateError(pageText)), 'StateError');
      expect(crashSummary(FlutterError(pageText)), 'FlutterError');
      expect(crashSummary(pageText), 'String');
    });
  });

  group('caught errors', () {
    late FlutterExceptionHandler? flutterHandler;
    late ErrorCallback? platformHandler;
    late FakeCrashReporter reporter;

    setUp(() {
      flutterHandler = FlutterError.onError;
      platformHandler = PlatformDispatcher.instance.onError;
      reporter = FakeCrashReporter();
      reportErrorsTo(reporter);
      // Keep the test's console quiet.
      FlutterError.presentError = (_) {};
    });

    tearDown(() {
      FlutterError.onError = flutterHandler;
      PlatformDispatcher.instance.onError = platformHandler;
      FlutterError.presentError = FlutterError.dumpErrorToConsole;
    });

    test('from Flutter are sent with the library that caught them', () {
      FlutterError.onError!(
        FlutterErrorDetails(
          exception: StateError('Lunch with Sam'),
          stack: StackTrace.current,
          library: 'widgets library',
        ),
      );
      expect(reporter.reports, [(summary: 'StateError', fatal: false, library: 'widgets library')]);
    });

    test('that Flutter calls expected, like a missing photo, are not sent', () {
      FlutterError.onError!(
        FlutterErrorDetails(
          exception: Exception('gone'),
          silent: true,
          library: 'image resource service',
        ),
      );
      expect(reporter.reports, isEmpty);
    });

    test('that nothing caught are sent as crashes', () {
      final handled = PlatformDispatcher.instance.onError!(ArgumentError('x'), StackTrace.current);
      expect(handled, isTrue);
      expect(reporter.reports, [(summary: 'ArgumentError', fatal: true, library: null)]);
    });
  });

  group('the Profile switch', () {
    Future<(FakeCrashReporter, SettingsRepository)> openProfile(
      WidgetTester tester, {
      bool firebase = true,
    }) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final reporter = FakeCrashReporter();
      final db = await pumpMyDay(
        tester,
        overrides: [
          firebaseReadyProvider.overrideWithValue(firebase),
          crashReporterProvider.overrideWithValue(reporter),
          authServiceProvider.overrideWithValue(FakeAuth()),
          cloudStoreProvider.overrideWithValue(FakeCloudStore()),
        ],
      );
      await tester.tap(find.bySemanticsLabel('Profile').last);
      await tester.pumpAndSettle();
      return (reporter, SettingsRepository(db));
    }

    final tile = find.widgetWithText(SwitchListTile, 'Send crash reports');

    testWidgets('is on to start, and turning it off stops reports', (tester) async {
      final (reporter, settings) = await openProfile(tester);
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);

      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      expect(reporter.enabled, [false]);
      expect(await readDb(tester, () => settings.get(SettingsRepository.crashReportsKey)), 'false');
      expect(await readDb(tester, () => crashReportsAreOn(settings)), isFalse);

      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(reporter.enabled, [false, true]);
    });

    testWidgets('is hidden when Firebase is not set up', (tester) async {
      await openProfile(tester, firebase: false);
      expect(find.text('App lock'), findsOneWidget);
      expect(tile, findsNothing);
    });
  });
}
