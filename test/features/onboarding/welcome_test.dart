import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/core/firebase/firebase_ready.dart';
import 'package:myday/core/sync/sync_controller.dart';
import 'package:myday/features/account/application/account_providers.dart';
import 'package:myday/features/onboarding/application/onboarding_providers.dart';
import 'package:myday/features/settings/data/settings_repository.dart';

import '../../core/sync/fake_cloud_store.dart';
import '../../helpers/fake_auth.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

class _FirstLaunch extends FirstLaunch {
  @override
  bool build() => true;
}

void main() {
  Future<AppDatabase> firstLaunch(WidgetTester tester, {List<Override> overrides = const []}) =>
      pumpMyDay(
        tester,
        overrides: [firstLaunchProvider.overrideWith(_FirstLaunch.new), ...overrides],
      );

  Future<String?> tourSeen(WidgetTester tester, AppDatabase db) async =>
      tester.runAsync<String?>(() => SettingsRepository(db).get(SettingsRepository.tourSeenKey));

  testWidgets('the first launch opens on the tour, and Next walks through 4 cards', (tester) async {
    final db = await firstLaunch(tester);

    expect(find.text('Every day deserves a page'), findsOneWidget);
    expect(find.bySemanticsLabel('Step 1 of 4'), findsOneWidget);
    for (final title in [
      'Start from a template',
      'Make each page yours',
      'Share it, keep it safe',
    ]) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
    expect(find.bySemanticsLabel('Step 4 of 4'), findsOneWidget);

    await tester.tap(find.text('Start writing'));
    await tester.pumpAndSettle();

    // Without Firebase there is no sign-in, so it goes straight Home.
    expect(find.text('Every day deserves a page'), findsNothing);
    expect(find.bySemanticsLabel('Home').last, findsOneWidget);
    expect(await tourSeen(tester, db), 'true');
  });

  testWidgets('swiping moves between cards too', (tester) async {
    await firstLaunch(tester);

    await tester.fling(find.text('Every day deserves a page'), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Start from a template'), findsOneWidget);
  });

  testWidgets('Skip remembers the tour and goes Home', (tester) async {
    final db = await firstLaunch(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Every day deserves a page'), findsNothing);
    expect(await tourSeen(tester, db), 'true');
  });

  testWidgets('with Firebase, the tour ends on sign-in, which can be skipped', (tester) async {
    await firstLaunch(
      tester,
      overrides: [
        firebaseReadyProvider.overrideWithValue(true),
        authServiceProvider.overrideWithValue(FakeAuth()),
        cloudStoreProvider.overrideWithValue(FakeCloudStore()),
      ],
    );

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.tap(find.text('Continue without account'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.bySemanticsLabel('Home').last, findsOneWidget);
  });

  testWidgets('later launches open on Home', (tester) async {
    await pumpMyDay(tester);

    expect(find.text('Every day deserves a page'), findsNothing);
  });

  testWidgets('the tour can be replayed from Profile, and returns there', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('Profile').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replay welcome tour'));
    await tester.pumpAndSettle();
    expect(find.text('Every day deserves a page'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Replay welcome tour'), findsOneWidget);
  });

  testWidgets('every card fits a small phone with text at 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await firstLaunch(tester);

    for (var i = 0; i < 4; i++) {
      expect(tester.takeException(), isNull, reason: 'card ${i + 1}');
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  test('a phone needs the tour until it is marked seen', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final settings = SettingsRepository(db);

    expect(await needsWelcomeTour(settings), isTrue);
    await settings.set(SettingsRepository.tourSeenKey, 'true');
    expect(await needsWelcomeTour(settings), isFalse);
  });
}
