import 'package:flutter_test/flutter_test.dart';
import 'package:myday/features/entries/data/entry_style.dart';
import 'package:myday/features/entries/data/page_palette.dart';

void main() {
  test('pages saved before backgrounds existed open on lined paper', () {
    final style = EntryStyle.fromJson({
      'font': 'Caveat',
      'fontSize': 22.0,
      'ink': 0xFF2B2A33,
      'paper': 'lined',
    });
    expect(style.background, const PageBackground.paper('lined'));
  });

  test('every kind of background survives a JSON round trip', () {
    for (final background in const [
      PageBackground.color(0xFFDFEBDD),
      PageBackground.gradient('ocean'),
      PageBackground.paper('grid', color: 0xFFFFF0C9),
      PageBackground.photo('photo-1'),
    ]) {
      expect(PageBackground.fromJson(background.toJson()), background);
    }
  });

  test('an unknown gradient or texture falls back to lined paper', () {
    const lined = PageBackground.paper('lined');
    expect(PageBackground.fromJson({'kind': 'gradient', 'gradient': 'lava'}), lined);
    expect(PageBackground.fromJson({'kind': 'paper', 'texture': 'silk'}), lined);
  });

  test('text is readable with any ink on any background', () {
    final backgrounds = [
      for (final c in pageColors.values) PageBackground.color(c),
      for (final g in pageGradients.keys) PageBackground.gradient(g),
      for (final t in pageTextures) PageBackground.paper(t),
      const PageBackground.photo('p'),
    ];
    for (final background in backgrounds) {
      for (final ink in pageInks.values) {
        final style = EntryStyle(ink: ink).withBackground(background);
        expect(
          isReadable(style.ink, background.behindText(style.ink)),
          isTrue,
          reason: '${background.toJson()} with ink ${ink.toRadixString(16)}',
        );
      }
    }
  });
}
