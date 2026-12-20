@Tags(['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/theme/app_theme.dart';
import 'package:myday/features/entries/application/entries_providers.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_style.dart';
import 'package:myday/features/story/application/story_capture.dart';
import 'package:myday/features/story/data/story_content.dart';
import 'package:myday/features/story/presentation/story_canvas.dart';
import 'package:myday/l10n/l10n.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

/// Draws a simple landscape so the pictures have something to show.
Future<void> writeLandscape(File file, Color sky, Color ground) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawColor(sky, BlendMode.src)
    ..drawCircle(const Offset(300, 70), 34, Paint()..color = const Color(0xFFFFE9A8))
    ..drawOval(const Rect.fromLTWH(-80, 130, 560, 260), Paint()..color = ground);
  final image = await recorder.endRecording().toImage(400, 225);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  file
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory documents;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    documents = Directory.systemTemp.createTempSync('myday_story');
    const scenes = {
      'sea': (Color(0xFF7FB7D6), Color(0xFF2F6F8F)),
      'hill': (Color(0xFFF6B48F), Color(0xFF6B8F5A)),
      'dusk': (Color(0xFF8E7CC3), Color(0xFF3D3560)),
    };
    for (final MapEntry(key: id, value: (sky, ground)) in scenes.entries) {
      await writeLandscape(File('${documents.path}/photos/$id.jpg'), sky, ground);
    }
  });
  tearDownAll(() => documents.deleteSync(recursive: true));

  final entry = Entry(
    id: 'a',
    entryDate: DateTime(2026, 12, 20),
    title: 'A day by the sea',
    coverPhotoId: 'sea',
    style: const EntryStyle(coverStyle: CoverStyle.rounded),
    blocks: const [
      ParagraphBlock(id: 'p', text: 'We walked to the lighthouse and back. It was freezing!'),
      ChecklistBlock(
        id: 'c',
        items: [
          ChecklistItem(id: '1', text: 'Hot chocolate', checked: true),
          ChecklistItem(id: '2', text: 'Swim'),
        ],
      ),
      PhotoBlock(id: 'x', photoId: 'hill', caption: 'The way home', halfWidth: true),
      PhotoBlock(id: 'y', photoId: 'dusk'),
      RatingBlock(id: 'r', label: 'The day', value: 4),
    ],
    createdAt: testNow,
    updatedAt: testNow,
  );

  /// Shows a story and captures it exactly as the app does.
  Future<Uint8List> render(WidgetTester tester, Entry entry, StoryLayout layout) async {
    tester.view.physicalSize = storySize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [documentsDirProvider.overrideWithValue(AsyncData(documents))],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Material(
            child: RepaintBoundary(
              key: key,
              child: StoryCanvas(entry: entry, layout: layout, options: const StoryOptions()),
            ),
          ),
        ),
      ),
    );
    await settle(tester, GoogleFonts.pendingFonts());
    // One more frame so late fonts are laid out; photos are awaited by
    // captureStory itself, as in the app.
    await tester.pump();
    return settle(tester, captureStory(key));
  }

  /// Compares on real time, since updating a picture writes a file.
  Future<void> expectPicture(WidgetTester tester, Uint8List png, String path) =>
      tester.runAsync(() => expectLater(png, matchesGoldenFile(path)));

  for (final layout in StoryLayout.values) {
    testWidgets('${layout.name} looks right and is 1080 x 1920', (tester) async {
      final png = await render(tester, entry, layout);
      final size = await tester.runAsync(() async {
        final image = await decodeImageFromList(png);
        return (image.width, image.height);
      });
      expect(size, (1080, 1920));
      await expectPicture(tester, png, 'goldens/${layout.name}.png');
    });
  }

  testWidgets('a very long page still fills the story', (tester) async {
    final long = entry.copyWith(
      coverPhotoId: () => null,
      blocks: [
        for (var i = 0; i < 30; i++)
          ParagraphBlock(id: '$i', text: 'Paragraph $i, about a long and winding day by the sea.'),
      ],
    );
    final png = await render(tester, long, StoryLayout.fullPage);
    await expectPicture(tester, png, 'goldens/fullPage_long.png');
  });

  testWidgets('a page without photos uses its own background for the quote', (tester) async {
    final plain = entry.copyWith(
      coverPhotoId: () => null,
      style: const EntryStyle().withBackground(const PageBackground.gradient('midnight')),
      blocks: entry.blocks.take(1).toList(),
    );
    final png = await render(tester, plain, StoryLayout.coverAndQuote);
    await expectPicture(tester, png, 'goldens/coverAndQuote_noPhoto.png');
  });
}
