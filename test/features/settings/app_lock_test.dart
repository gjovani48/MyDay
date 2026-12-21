import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/app.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/settings/application/app_lock.dart';
import 'package:myday/features/settings/data/device_lock.dart';
import 'package:myday/features/settings/data/settings_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

/// Answers the phone's unlock prompt with [answers], in order (then
/// "unlocked"), and remembers each prompt's reason.
class FakeDeviceLock implements DeviceLock {
  FakeDeviceLock({this.available = true, List<UnlockResult> answers = const []})
    : answers = [...answers];

  bool available;
  final List<UnlockResult> answers;
  final reasons = <String>[];

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<UnlockResult> unlock({required String reason}) async {
    reasons.add(reason);
    return answers.isEmpty ? UnlockResult.unlocked : answers.removeAt(0);
  }
}

void main() {
  late FakeDeviceLock device;
  late DateTime now;

  setUp(() {
    device = FakeDeviceLock();
    now = testNow;
  });

  final lockTitle = find.text('MyDay is locked');
  final cover = find.byKey(const ValueKey('privacyCover'));

  Future<AppDatabase> start(WidgetTester tester, {bool lockOn = false}) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = memoryDatabase();
    if (lockOn) {
      await tester.runAsync(
        () => SettingsRepository(db).set(SettingsRepository.appLockKey, 'true'),
      );
    }
    await pumpMyDay(
      tester,
      db: db,
      clock: () => now,
      overrides: [deviceLockProvider.overrideWithValue(device)],
    );
    // Tests start with no lifecycle state; a phone opens the app "resumed".
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    return db;
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MyDayApp)));

  Future<String?> savedSetting(WidgetTester tester, AppDatabase db) =>
      readDb(tester, () => SettingsRepository(db).get(SettingsRepository.appLockKey));

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Profile').last);
    await tester.pumpAndSettle();
  }

  /// Moves the app through the real order of lifecycle states.
  Future<void> leaveApp(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
  }

  Future<void> returnToApp(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
  }

  group('Profile switch', () {
    testWidgets('turning app lock on asks the phone first, then saves it', (tester) async {
      final db = await start(tester);
      await openProfile(tester);

      await tester.tap(find.text('App lock'));
      await tester.pumpAndSettle();

      expect(device.reasons, ['Turn on app lock for MyDay']);
      expect(await savedSetting(tester, db), 'true');
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).value, isTrue);
      // Turning it on doesn't lock the app straight away.
      expect(lockTitle, findsNothing);
    });

    testWidgets('it stays off when the phone has no passcode', (tester) async {
      device.available = false;
      final db = await start(tester);
      await openProfile(tester);

      await tester.tap(find.text('App lock'));
      await tester.pumpAndSettle();

      expect(
        find.text('Set up a passcode on your phone first, then turn on app lock.'),
        findsOneWidget,
      );
      expect(device.reasons, isEmpty);
      expect(await savedSetting(tester, db), isNull);
    });

    testWidgets('it stays off when the check is cancelled', (tester) async {
      device = FakeDeviceLock(answers: [UnlockResult.cancelled]);
      final db = await start(tester);
      await openProfile(tester);

      await tester.tap(find.text('App lock'));
      await tester.pumpAndSettle();

      expect(await savedSetting(tester, db), isNull);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('turning it off also asks the phone', (tester) async {
      final db = await start(tester, lockOn: true);
      await openProfile(tester);

      await tester.tap(find.text('App lock'));
      await tester.pumpAndSettle();

      expect(device.reasons, ['Turn off app lock for MyDay']);
      expect(await savedSetting(tester, db), 'false');
    });
  });

  group('Lock screen', () {
    testWidgets('hides the diary until the phone unlocks it', (tester) async {
      // The first prompt is closed; the Unlock button tries again.
      device = FakeDeviceLock(answers: [UnlockResult.cancelled]);
      final semantics = tester.ensureSemantics();
      await start(tester, lockOn: true);
      containerOf(tester).read(appLockProvider.notifier).lock();
      await tester.pumpAndSettle();

      expect(lockTitle, findsOneWidget);
      // It asked once by itself as it appeared.
      expect(device.reasons, ['Unlock your diary']);
      // The pages underneath can't be reached by a screen reader.
      expect(find.semantics.byLabel('New page'), findsNothing);

      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();

      expect(lockTitle, findsNothing);
      expect(find.semantics.byLabel('New page'), findsOne);
      semantics.dispose();
    });

    testWidgets('says so when there were too many tries', (tester) async {
      device = FakeDeviceLock(answers: [UnlockResult.lockedOut]);
      await start(tester, lockOn: true);
      containerOf(tester).read(appLockProvider.notifier).lock();
      await tester.pumpAndSettle();

      expect(lockTitle, findsOneWidget);
      expect(find.text('Too many tries. Unlock your phone, then try again.'), findsOneWidget);
    });

    testWidgets('opens if the phone no longer has a lock set up', (tester) async {
      device = FakeDeviceLock(answers: [UnlockResult.notSetUp]);
      await start(tester, lockOn: true);
      containerOf(tester).read(appLockProvider.notifier).lock();
      await tester.pumpAndSettle();

      expect(lockTitle, findsNothing);
    });
  });

  group('Leaving the app', () {
    testWidgets('covers the pages, and locks after a minute away', (tester) async {
      await start(tester, lockOn: true);

      await leaveApp(tester);
      expect(cover, findsOneWidget);

      now = now.add(lockAfterAway);
      device.answers.add(UnlockResult.cancelled);
      await returnToApp(tester);

      expect(cover, findsNothing);
      expect(lockTitle, findsOneWidget);
    });

    testWidgets('a short trip away only covers, it does not lock', (tester) async {
      await start(tester, lockOn: true);

      await leaveApp(tester);
      now = now.add(const Duration(seconds: 20));
      await returnToApp(tester);

      expect(cover, findsNothing);
      expect(lockTitle, findsNothing);
    });

    testWidgets('nothing happens while app lock is off', (tester) async {
      await start(tester);

      await leaveApp(tester);
      expect(cover, findsNothing);
      now = now.add(const Duration(hours: 1));
      await returnToApp(tester);

      expect(lockTitle, findsNothing);
    });
  });
}
