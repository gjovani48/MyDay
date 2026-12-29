import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/app.dart';
import 'package:myday/app/startup.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/core/firebase/firebase_ready.dart';
import 'package:myday/core/sync/sync_controller.dart';
import 'package:myday/features/account/application/account_providers.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/onboarding/application/onboarding_providers.dart';
import 'package:myday/features/onboarding/application/tips.dart';

import 'core/sync/fake_cloud_store.dart';
import 'features/onboarding/coach_marks_test.dart' show fontTip, newPageTip, savedTip, shareTip;
import 'helpers/fake_auth.dart';
import 'helpers/test_app.dart';

/// A new person's first launch, start to finish, then the second launch:
/// the whole path through the welcome tour, sign-in, the first tips and the
/// first page, started the way main.dart starts the app.
void main() {
  late AppDatabase db;
  late FakeAuth auth;
  late FakeCloudStore cloud;
  ProviderContainer? open;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    db = memoryDatabase();
    auth = FakeAuth();
    cloud = FakeCloudStore();
  });

  /// Opens MyDay as main does: prepareFirstScreen, then the app.
  Future<ProviderContainer> launch(WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        ...testOverrides(db, tips: true),
        firebaseReadyProvider.overrideWithValue(true),
        authServiceProvider.overrideWithValue(auth),
        cloudStoreProvider.overrideWithValue(cloud),
      ],
    );
    open = container;
    await tester.runAsync(() => prepareFirstScreen(container));
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyDayApp()),
    );
    startBackgroundWork(container);
    await tester.pumpAndSettle();
    return container;
  }

  /// Closes the app, keeping its database, like swiping it away.
  Future<void> close(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    open = null;
    await tester.pump(const Duration(seconds: 1));
  }

  /// Lets database work in the background finish (it runs on real time).
  Future<void> settleDatabase(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
    }
  }

  Future<void> waitForTip(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Future<void> gotIt(WidgetTester tester, String tip) async {
    await waitForTip(tester);
    expect(find.text(tip), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new person goes from the tour to their first page, and the next launch opens '
      'on Home', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() async {
      if (open case final app?) await close(tester, app);
      await tester.runAsync(db.close);
    });

    // First launch: the tour.
    var app = await launch(tester);
    expect(app.read(firstLaunchProvider), isTrue);
    expect(find.text('Every day deserves a page'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Start writing'));
    await tester.pumpAndSettle();

    // Then sign-in, with Google.
    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    // Home, greeting them by their Google first name, with the New page tip.
    expect(find.textContaining('Jov'), findsWidgets);
    await gotIt(tester, newPageTip);

    // The first page, with its three tips in turn.
    await tester.tap(find.bySemanticsLabel('New page'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Blank page'));
    await tester.pumpAndSettle();
    await gotIt(tester, fontTip);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'My first page');
    await tester.pump(const Duration(seconds: 1));
    await gotIt(tester, savedTip);
    await gotIt(tester, shareTip);

    // Back on Home, the page is there, and it's backed up 5 s later.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('My first page'), findsWidgets);
    await settleDatabase(tester);
    await tester.pump(SyncController.editDelay + const Duration(seconds: 1));
    await settleDatabase(tester);
    expect(cloud.count(jov.uid), 1);

    await close(tester, app);

    // Second launch: straight to Home, no tour, no tips, still signed in.
    app = await launch(tester);
    expect(app.read(firstLaunchProvider), isFalse);
    expect(find.text('Every day deserves a page'), findsNothing);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('My first page'), findsWidgets);
    await waitForTip(tester);
    expect(find.text('Got it'), findsNothing);
    expect(app.read(accountProvider).value, jov);
    final pages = await tester.runAsync(() => EntryRepository(db).allLive());
    expect(pages!.single.title, 'My first page');
    expect(app.read(tipsProvider).value?.seen, Tip.values.toSet());

    await close(tester, app);
  });
}
