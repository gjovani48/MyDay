import 'package:flutter_test/flutter_test.dart';
import 'package:myday/features/entries/data/entry_style.dart';
import 'package:myday/features/entries/data/page_designs.dart';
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
      PageBackground.design('film-roll'),
    ]) {
      expect(PageBackground.fromJson(background.toJson()), background);
    }
  });

  test('an unknown gradient or texture falls back to lined paper', () {
    const lined = PageBackground.paper('lined');
    expect(PageBackground.fromJson({'kind': 'gradient', 'gradient': 'lava'}), lined);
    expect(PageBackground.fromJson({'kind': 'paper', 'texture': 'silk'}), lined);
    expect(PageBackground.fromJson({'kind': 'design', 'design': 'lava'}), lined);
  });

  test('a designed style survives a round trip, and a new font replaces its title font', () {
    const style = EntryStyle(
      background: PageBackground.design('moon-journal'),
      titleFont: 'Italiana',
      titleScale: 1.2,
      accent: 0xFFE9D9A6,
      centered: true,
    );
    final read = EntryStyle.fromJson(style.toJson());
    expect(read.toJson(), style.toJson());
    expect(read.titleFont, 'Italiana');
    expect(read.withFont('Caveat').titleFont, isNull);
    // Light gold can't be read on cream, so labels fall back to the ink.
    final onCream = read.withBackground(const PageBackground.color(0xFFFFFDF8));
    expect(onCream.readableAccent, onCream.ink);
  });

  test('text is readable with any ink on any background', () {
    final backgrounds = [
      for (final c in pageColors.values) PageBackground.color(c),
      for (final g in pageGradients.keys) PageBackground.gradient(g),
      for (final t in pageTextures) PageBackground.paper(t),
      for (final d in pageDesigns.keys) PageBackground.design(d),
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
