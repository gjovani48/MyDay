import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/core/sync/sync_controller.dart';
import 'package:myday/features/account/application/account_providers.dart';
import 'package:myday/features/account/data/auth_service.dart';
import 'package:myday/features/account/presentation/account_card.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../core/sync/fake_cloud_store.dart';
import '../../helpers/fake_auth.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

void main() {
  late FakeAuth auth;
  late FakeCloudStore cloud;

  setUp(() {
    auth = FakeAuth();
    cloud = FakeCloudStore();
  });

  Future<AppDatabase> openProfile(WidgetTester tester, {List<Entry> pages = const []}) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = memoryDatabase();
    for (final page in pages) {
      await tester.runAsync(() => EntryRepository(db).saveEntry(page));
    }
    await pumpMyDay(
      tester,
      db: db,
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        cloudStoreProvider.overrideWithValue(cloud),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Profile').last);
    await tester.pumpAndSettle();
    return db;
  }

  final page = Entry(
    id: 'page-1',
    entryDate: DateTime(2026, 12, 19),
    title: 'Yesterday',
    blocks: const [ParagraphBlock(id: 'b1', text: 'A good day')],
    createdAt: DateTime(2026, 12, 19, 20),
    updatedAt: DateTime(2026, 12, 19, 20),
  );

  testWidgets('signed out, Profile offers sign-in, and skipping goes back', (tester) async {
    await openProfile(tester);

    expect(find.text('Back up to the cloud'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.text('Continue without account'));
    await tester.pumpAndSettle();

    expect(find.text('Back up to the cloud'), findsOneWidget);
  });

  testWidgets('signing in with Google backs up the pages on this phone', (tester) async {
    await openProfile(tester, pages: [page]);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Jov Garcia'), findsOneWidget);
    expect(find.text('Signed in with Google'), findsOneWidget);
    expect(find.textContaining('Last backup:'), findsOneWidget);
    expect(cloud.entry(jov.uid, 'page-1')?.title, 'Yesterday');
  });

  testWidgets('backing out of Google stays on the sign-in screen', (tester) async {
    auth.next = null;
    await openProfile(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failed sign-in says so', (tester) async {
    auth.error = Exception('network');
    await openProfile(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't sign in. Check your connection and try again."), findsOneWidget);
  });

  testWidgets('a failed backup says it will try again', (tester) async {
    auth.current = jov;
    cloud.failNext = Exception('offline');
    await openProfile(tester);

    expect(find.textContaining("Couldn't back up. Trying again soon."), findsOneWidget);

    await tester.tap(find.text('Back up now'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last backup:'), findsOneWidget);
  });

  testWidgets('signing out keeps the pages and shows sign-in again', (tester) async {
    auth.current = jov;
    final db = await openProfile(tester, pages: [page]);

    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Back up to the cloud'), findsOneWidget);
    final left = await tester.runAsync(() => EntryRepository(db).allLive());
    expect(left, hasLength(1));
    expect(await tester.runAsync(() => db.select(db.profile).get()), isEmpty);
  });

  testWidgets('an edit is backed up 5 seconds after writing stops', (tester) async {
    auth.current = jov;
    final db = await openProfile(tester);

    await tester.runAsync(() => EntryRepository(db).saveEntry(page));
    await tester.pump(const Duration(seconds: 4));
    expect(cloud.entry(jov.uid, 'page-1'), isNull);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(cloud.entry(jov.uid, 'page-1')?.title, 'Yesterday');
  });

  testWidgets('automatic backup can be turned off', (tester) async {
    auth.current = jov;
    await openProfile(tester);

    await tester.ensureVisible(find.text('Automatic backup'));
    await tester.tap(find.text('Automatic backup'));
    await tester.pumpAndSettle();

    final tile = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Automatic backup'),
    );
    expect(tile.value, isFalse);
  });

  group('delete account', () {
    /// Signed in with a backed-up page, then Delete account and its
    /// confirmation tapped.
    Future<AppDatabase> deleteAccount(WidgetTester tester, {bool confirm = true}) async {
      auth.current = jov;
      final db = await openProfile(tester, pages: [page]);
      expect(cloud.count(jov.uid), 1);

      await tester.ensureVisible(find.text('Delete account'));
      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();
      expect(find.text('Delete your account?'), findsOneWidget);
      await tester.tap(
        confirm ? find.widgetWithText(FilledButton, 'Delete account') : find.text('Cancel'),
      );
      await tester.pumpAndSettle();
      return db;
    }

    testWidgets('deletes the cloud backup and the account, and keeps the pages', (tester) async {
      final db = await deleteAccount(tester);

      expect(cloud.count(jov.uid), 0);
      expect(cloud.profiles, isEmpty);
      expect(auth.deletedAccounts, [jov.uid]);
      expect(
        find.text('Your account is deleted. Your pages are still on this phone.'),
        findsOneWidget,
      );
      expect(find.text('Back up to the cloud'), findsOneWidget);
      expect(await tester.runAsync(() => EntryRepository(db).allLive()), hasLength(1));
      expect(await tester.runAsync(() => db.select(db.profile).get()), isEmpty);
      expect(find.text('Deleting your account…'), findsNothing);
    });

    testWidgets('Cancel deletes nothing', (tester) async {
      await deleteAccount(tester, confirm: false);

      expect(cloud.count(jov.uid), 1);
      expect(auth.deletedAccounts, isEmpty);
      expect(find.text('Jov Garcia'), findsOneWidget);
    });

    testWidgets('backing out of Google deletes nothing', (tester) async {
      auth.identity = IdentityCheck.cancelled;
      await deleteAccount(tester);

      expect(cloud.count(jov.uid), 1);
      expect(cloud.requests, isNot(contains('delete all')));
      expect(auth.deletedAccounts, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Deleting your account…'), findsNothing);
    });

    testWidgets('confirming with another Google account deletes nothing', (tester) async {
      auth.identity = IdentityCheck.wrongAccount;
      await deleteAccount(tester);

      expect(cloud.count(jov.uid), 1);
      expect(auth.deletedAccounts, isEmpty);
      expect(find.textContaining("That's a different Google account."), findsOneWidget);
    });

    testWidgets('without a connection it says so, and stays signed in', (tester) async {
      auth.current = jov;
      await openProfile(tester, pages: [page]);
      cloud.failNext = Exception('offline');

      await tester.ensureVisible(find.text('Delete account'));
      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't delete your account. Check your connection and try again."),
        findsOneWidget,
      );
      expect(auth.deletedAccounts, isEmpty);
      expect(cloud.count(jov.uid), 1);
      expect(find.text('Jov Garcia'), findsOneWidget);
    });

    testWidgets('no page is backed up while the account is being deleted', (tester) async {
      auth.current = jov;
      final db = await openProfile(tester, pages: [page]);
      auth.whileDeleting = () async {
        // An edit and a tap on Back up now, mid-way.
        await EntryRepository(db).saveEntry(page.copyWith(title: 'Edited'));
        final container = ProviderScope.containerOf(tester.element(find.byType(AccountCard)));
        await container.read(syncControllerProvider.notifier).backUpNow();
      };
      final puts = cloud.requests.where((r) => r.startsWith('put')).length;

      await tester.ensureVisible(find.text('Delete account'));
      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));

      expect(cloud.requests.where((r) => r.startsWith('put')).length, puts);
      expect(cloud.count(jov.uid), 0);
    });
  });
}
