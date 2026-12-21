import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myday/core/sync/firestore_cloud_store.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_style.dart';

Entry _page() => Entry(
  id: 'page-1',
  entryDate: DateTime(2026, 12, 20),
  title: 'Run day',
  mood: 4,
  templateId: 'run_splits',
  style: const EntryStyle(fontSize: 24),
  blocks: [
    ParagraphBlock(id: 'p1', text: 'Felt good'),
    TableBlock(
      id: 't1',
      columns: const ['Km', 'Time'],
      rows: const [
        ['1', '5:10'],
        ['2', '5:02'],
      ],
    ),
  ],
  createdAt: DateTime.utc(2026, 12, 20, 8, 1, 2),
  updatedAt: DateTime.utc(2026, 12, 20, 9, 3, 4),
  deletedAt: DateTime.utc(2026, 12, 21),
);

/// What Firestore hands back: the server's time instead of the sentinel.
Map<String, dynamic> _stored(Map<String, dynamic> data, DateTime server) => {
  ...data,
  'serverUpdatedAt': Timestamp.fromDate(server),
};

bool _hasListInList(Object? value, {bool insideList = false}) => switch (value) {
  List() when insideList => true,
  List() => value.any((v) => _hasListInList(v, insideList: true)),
  Map() => value.values.any((v) => _hasListInList(v)),
  _ => false,
};

void main() {
  test('a page goes to the cloud and comes back the same', () {
    final page = _page();
    final data = entryToCloud(page, serverTime: 'SERVER');
    final server = DateTime.utc(2026, 12, 20, 9, 3, 5);

    final back = cloudToEntry(_stored(data, server))!;

    expect(back.entry.toJson(), page.toJson());
    expect(back.serverUpdatedAt.isAtSameMomentAs(server), isTrue);
  });

  test('times are Timestamps and the server sets serverUpdatedAt', () {
    final data = entryToCloud(_page(), serverTime: 'SERVER');

    expect(data['createdAt'], isA<Timestamp>());
    expect(data['updatedAt'], Timestamp.fromDate(DateTime.utc(2026, 12, 20, 9, 3, 4)));
    expect(data['deletedAt'], isA<Timestamp>());
    expect(data['serverUpdatedAt'], 'SERVER');
    expect(data['entryDate'], '2026-12-20');
  });

  test('only the fields the security rules allow are sent', () {
    final data = entryToCloud(_page(), serverTime: 'SERVER');

    expect(data.keys.toSet(), {
      'id', 'entryDate', 'title', 'mood', 'templateId', 'style', 'coverPhotoId', //
      'blocks', 'createdAt', 'updatedAt', 'deletedAt', 'serverUpdatedAt',
    });
  });

  test('table rows are wrapped, as Firestore has no list inside a list', () {
    final data = entryToCloud(_page(), serverTime: 'SERVER');

    expect(_hasListInList(data), isFalse);
    expect(_hasListInList(_page().toJson()), isTrue);
  });

  test('a page that can not be read is skipped, not thrown', () {
    expect(cloudToEntry({'id': 'x'}), isNull);
    expect(
      cloudToEntry({'id': 'x', 'serverUpdatedAt': Timestamp.fromDate(DateTime(2026))}),
      isNull,
    );
  });
}
