import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/features/editor/data/photo_picker.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

/// Stands in for the gallery, camera and crop screens. [crop] decides what
/// each crop returns: a cropped file's path, or null for Cancel.
class FakePhotoPicker implements PhotoPicker {
  FakePhotoPicker({required this.gallery, required this.crop});

  final List<String> gallery;
  final String? Function(String original) crop;
  final cropped = <String>[];
  var picks = 0;

  @override
  Future<String?> pickOne({bool camera = false}) async {
    picks++;
    return gallery.first;
  }

  @override
  Future<List<String>> pickMany() async {
    picks++;
    return gallery;
  }

  @override
  Future<PickedPhoto?> cropPhoto(String original, {required String title}) async {
    cropped.add(original);
    final path = crop(original);
    return path == null ? null : (path: path, original: original);
  }

  @override
  Future<List<PickedPhoto>> cropEach(List<String> originals, {required String title}) async => [
    for (final original in originals) ?await cropPhoto(original, title: title),
  ];

  @override
  Future<String?> cropCover(String path, {required String title}) async => path;
}

void main() {
  late Directory documents;
  late String sunset;
  late String beach;
  late String croppedFile;

  setUp(() {
    documents = Directory.systemTemp.createTempSync('myday_crop');
    sunset = writeTestPhoto(documents, 'sunset.png');
    beach = writeTestPhoto(documents, 'beach.png');
    croppedFile = writeTestPhoto(documents, 'cropped.png');
  });
  tearDown(() => documents.deleteSync(recursive: true));

  /// Lets file copies (real time) and frames (test time) take turns until
  /// [finder] matches.
  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(finder, findsWidgets);
  }

  Future<void> openPage(WidgetTester tester, FakePhotoPicker picker) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMyDay(
      tester,
      documents: documents,
      overrides: [photoPickerProvider.overrideWithValue(picker)],
    );
    await openBlankPage(tester);
  }

  Future<void> addFromGallery(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Photos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
  }

  final cropButton = find.byTooltip('Crop or rotate');

  testWidgets('each photo from the gallery is cropped before it goes in the page', (tester) async {
    // The beach crop is cancelled, so only the sunset goes in.
    final picker = FakePhotoPicker(
      gallery: [sunset, beach],
      crop: (original) => original == sunset ? croppedFile : null,
    );
    await openPage(tester, picker);

    await addFromGallery(tester);
    await pumpUntil(tester, cropButton);

    expect(picker.cropped, [sunset, beach]);
    expect(cropButton, findsOneWidget);
  });

  testWidgets('cropping again starts from the uncropped photo', (tester) async {
    final picker = FakePhotoPicker(gallery: [sunset], crop: (_) => croppedFile);
    await openPage(tester, picker);
    await addFromGallery(tester);
    await pumpUntil(tester, cropButton);

    await tester.tap(cropButton);
    await pumpUntil(tester, cropButton);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(picker.cropped, hasLength(2));
    expect(picker.cropped.last, endsWith('_original.jpg'));
    expect(picker.picks, 1);
  });

  testWidgets('a photo in the page can be cropped or replaced from its menu', (tester) async {
    final picker = FakePhotoPicker(gallery: [sunset], crop: (_) => croppedFile);
    await openPage(tester, picker);
    await addFromGallery(tester);
    await pumpUntil(tester, cropButton);
    // Close the sheet to get back to the page.
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();

    // Blocks: paragraph, photo, paragraph. The photo's menu is the second.
    await tester.tap(find.byTooltip('Block options').at(1));
    await tester.pumpAndSettle();
    expect(find.text('Crop or rotate'), findsOneWidget);
    await tester.tap(find.text('Replace photo'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    // A new pick, cropped like any other.
    expect(picker.picks, 2);
    expect(picker.cropped, [sunset, sunset]);
  });
}
