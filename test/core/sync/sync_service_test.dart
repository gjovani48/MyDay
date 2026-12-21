import 'package:flutter_test/flutter_test.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/core/sync/sync_service.dart';
import 'package:myday/features/account/data/auth_service.dart';
import 'package:myday/features/account/data/profile_repository.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/settings/data/settings_repository.dart';

import '../../helpers/test_app.dart';
import 'fake_cloud_store.dart';

const jov = Account(uid: 'uid-jov', provider: 'google.com', displayName: 'Jov Garcia');

/// One phone signed in to [cloud].
class Phone {
  Phone(this.cloud) : db = memoryDatabase();

  final FakeCloudStore cloud;
  final AppDatabase db;
  var now = testNow;
  late final entries = EntryRepository(db, clock: () => now);
  late final profile = ProfileRepository(db);
  late final sync = SyncService(
    entries: entries,
    profile: profile,
    settings: SettingsRepository(db),
    cloud: cloud,
    clock: () => now,
  );

  Future<List<String>> queued() async => [for (final q in await entries.queue.entries()) q.entryId];
}

Entry page(String id, {String text = 'Hello', DateTime? updated}) => Entry(
  id: id,
  entryDate: DateTime(2026, 12, 20),
  title: 'Page $id',
  blocks: [ParagraphBlock(id: 'b-$id', text: text)],
  createdAt: DateTime(2026, 12, 20, 8),
  updatedAt: updated ?? DateTime(2026, 12, 20, 9),
);

void main() {
  late FakeCloudStore cloud;
  late Phone phone;

  setUp(() {
    cloud = FakeCloudStore();
    phone = Phone(cloud);
  });
  tearDown(() => phone.db.close());

  test('saving or deleting a page queues it for backup, once per page', () async {
    await phone.entries.saveEntry(page('a'));
    await phone.entries.saveEntry(page('a', text: 'Hello again'));
    await phone.entries.saveEntry(page('b'));
    await phone.entries.deleteEntry('b');

    expect(await phone.queued(), ['a', 'b']);
  });

  test('signing in uploads the pages already on the phone', () async {
    await phone.entries.saveEntry(page('a'));
    await phone.entries.saveEntry(page('b'));
    await phone.entries.queue.remove([
      for (final q in await phone.entries.queue.entries()) q.rowId,
    ]);

    await phone.sync.signedIn(jov);
    final result = await phone.sync.run(jov);

    expect(result.uploaded, 2);
    expect(cloud.entry(jov.uid, 'a')?.title, 'Page a');
    expect(await phone.queued(), isEmpty);
    expect(cloud.profiles[jov.uid], jov);
    expect((await phone.profile.get())?.lastBackupAt, testNow);
  });

  test('a deleted page goes to the cloud as a tombstone', () async {
    await phone.entries.saveEntry(page('a'));
    await phone.sync.signedIn(jov);
    await phone.sync.run(jov);

    await phone.entries.deleteEntry('a');
    await phone.sync.run(jov);

    expect(cloud.entry(jov.uid, 'a')?.deletedAt, isNotNull);
  });

  test('a new phone restores every page, 200 at a time, and sends none back', () async {
    for (var i = 0; i < 450; i++) {
      cloud.seed(jov.uid, page('p$i'));
    }

    await phone.sync.signedIn(jov);
    final result = await phone.sync.run(jov);

    expect(result.downloaded, 450);
    expect(result.uploaded, 0);
    expect((await phone.entries.allLive()).length, 450);
    expect(cloud.requests.where((r) => r == 'get').length, 3);
    expect(await phone.queued(), isEmpty);
  });

  test('the newer copy of a page wins, in either direction', () async {
    await phone.entries.saveEntry(
      page('mine-newer', text: 'phone', updated: DateTime(2026, 12, 20, 11)),
    );
    await phone.entries.saveEntry(
      page('cloud-newer', text: 'phone', updated: DateTime(2026, 12, 20, 9)),
    );
    cloud
      ..seed(jov.uid, page('mine-newer', text: 'cloud', updated: DateTime(2026, 12, 20, 10)))
      ..seed(jov.uid, page('cloud-newer', text: 'cloud', updated: DateTime(2026, 12, 20, 10)));

    await phone.sync.signedIn(jov);
    final result = await phone.sync.run(jov);

    expect(result.downloaded, 1);
    expect((await phone.entries.getEntry('cloud-newer'))!.bodyText, 'cloud');
    expect((await phone.entries.getEntry('mine-newer'))!.bodyText, 'phone');
    expect(cloud.entry(jov.uid, 'mine-newer')!.bodyText, 'phone');
    expect(cloud.entry(jov.uid, 'cloud-newer')!.bodyText, 'cloud');
  });

  test('a page the cloud already has is not uploaded again', () async {
    await phone.entries.saveEntry(page('a'));
    cloud.seed(jov.uid, page('a'));

    await phone.sync.signedIn(jov);
    final result = await phone.sync.run(jov);

    expect(result.uploaded, 0);
    expect(cloud.requests, ['get']);
  });

  test('a page deleted on another phone is deleted here', () async {
    await phone.entries.saveEntry(page('a'));
    await phone.sync.signedIn(jov);
    await phone.sync.run(jov);

    final deleted = page('a', updated: DateTime(2026, 12, 20, 12));
    cloud.seed(jov.uid, deleted.copyWith(deletedAt: () => DateTime(2026, 12, 20, 12)));
    await phone.sync.run(jov);

    expect(await phone.entries.allLive(), isEmpty);
  });

  test('later runs only download what changed since the last one', () async {
    cloud.seed(jov.uid, page('a'));
    await phone.sync.signedIn(jov);
    await phone.sync.run(jov);

    cloud.seed(jov.uid, page('b'));
    final result = await phone.sync.run(jov);

    expect(result.downloaded, 1);
    expect((await phone.entries.allLive()).length, 2);
  });

  test('when the upload fails, the pages stay queued for the next run', () async {
    await phone.entries.saveEntry(page('a'));
    await phone.sync.signedIn(jov);
    cloud.whileUploading = () async => cloud.failNext = Exception('offline');

    await expectLater(phone.sync.run(jov), throwsException);
    expect(await phone.queued(), ['a']);
    expect((await phone.db.select(phone.db.syncQueue).getSingle()).attempts, 1);

    cloud.whileUploading = null;
    await phone.sync.run(jov);
    expect(await phone.queued(), isEmpty);
    expect(cloud.entry(jov.uid, 'a'), isNotNull);
  });

  test('an edit made while uploading is sent next time, not lost', () async {
    await phone.entries.saveEntry(page('a'));
    await phone.sync.signedIn(jov);
    cloud.whileUploading = () async {
      cloud.whileUploading = null;
      phone.now = testNow.add(const Duration(minutes: 1));
      await phone.entries.saveEntry(page('a', text: 'edited', updated: phone.now));
    };

    await phone.sync.run(jov);

    expect(await phone.queued(), ['a']);
    await phone.sync.run(jov);
    expect(cloud.entry(jov.uid, 'a')!.bodyText, 'edited');
  });

  test('signing in as someone else replaces the saved profile', () async {
    await phone.sync.signedIn(jov);
    const other = Account(uid: 'uid-2', provider: 'google.com');

    await phone.sync.signedIn(other);

    expect((await phone.profile.get())?.uid, 'uid-2');
    await phone.sync.signedOut();
    expect(await phone.profile.get(), isNull);
  });
}
