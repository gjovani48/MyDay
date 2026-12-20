import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/features/story/data/story_sharer.dart';

import '../../helpers/pump_app.dart';

class FakeSharer extends StorySharer {
  final shared = <Uint8List>[];
  final saved = <Uint8List>[];
  bool allowed = true;

  @override
  Future<void> share(Uint8List png, {Rect? origin}) async => shared.add(png);

  @override
  Future<bool> saveToPhotos(Uint8List png) async {
    if (allowed) saved.add(png);
    return allowed;
  }
}

void main() {
  late FakeSharer sharer;
  setUp(() => sharer = FakeSharer());

  Future<void> openStory(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMyDay(tester, overrides: [storySharerProvider.overrideWithValue(sharer)]);
    await openBlankPage(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Sunday');
    await tester.enterText(
      find.widgetWithText(TextField, 'Write about your day…'),
      'We walked to the sea. It was freezing cold!',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Share as a story'));
    await tester.pumpAndSettle();
  }

  /// Taps a button that makes the image, which needs real time to finish.
  Future<void> tapExport(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a blank page cannot be shared', (tester) async {
    await pumpMyDay(tester);
    await openBlankPage(tester);
    final button = tester.widget<IconButton>(
      find.ancestor(of: find.byIcon(Icons.ios_share_rounded), matching: find.byType(IconButton)),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('switches and quotes change the story', (tester) async {
    await openStory(tester);
    expect(find.text('“We walked to the sea.”'), findsOneWidget);
    expect(find.text('December 20, 2026'), findsWidgets);

    await tester.tap(find.text('Another quote'));
    await tester.tap(find.widgetWithText(FilterChip, 'Date'));
    await tester.pumpAndSettle();
    expect(find.text('“It was freezing cold!”'), findsOneWidget);
    expect(find.text('December 20, 2026'), findsNothing);
    // No mood was picked, so there's nothing to switch.
    expect(find.text('Mood'), findsNothing);
  });

  testWidgets('shares and saves a PNG', (tester) async {
    await openStory(tester);
    await tapExport(tester, 'Share');
    expect(sharer.shared, hasLength(1));
    expect(sharer.shared.single.sublist(1, 4), 'PNG'.codeUnits);

    await tapExport(tester, 'Save');
    expect(sharer.saved, hasLength(1));
    expect(find.text('Saved to Photos'), findsOneWidget);
  });

  testWidgets('explains when Photos access is off', (tester) async {
    sharer.allowed = false;
    await openStory(tester);
    await tapExport(tester, 'Save');
    expect(find.textContaining("isn't allowed to add to your photos"), findsOneWidget);
  });
}
