import 'package:flutter_test/flutter_test.dart';
import 'package:myday/features/entries/data/entry_style.dart';
import 'package:myday/features/entries/data/page_palette.dart';
import 'package:myday/features/entries/presentation/page_text_styles.dart';
import 'package:myday/features/templates/data/template_repository.dart';

/// Faded page text (hints, the page number, ticked items) and faded icons
/// stay readable on every template, every page colour and every gradient.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  double worstContrast(PageTextStyles styles, double alpha, double minimum) {
    final faded = styles.faded(alpha, minimum: minimum);
    return styles.backdrop
        .map((b) => contrastRatio(blendInk(faded.toARGB32() | 0xFF000000, faded.a, b), b))
        .reduce((a, b) => a < b ? a : b);
  }

  test('readableAlpha keeps the fade when it is readable, and lessens it when not', () {
    const ink = 0xFF2B2A33, cream = 0xFFFFFDF8;
    expect(readableAlpha(ink, const [cream], 0.9), 0.9);
    final a = readableAlpha(ink, const [cream], 0.3);
    expect(a, greaterThan(0.3));
    expect(contrastRatio(blendInk(ink, a, cream), cream), greaterThanOrEqualTo(minContrast));
    // Ink that can't be read even at full strength stays at full strength.
    expect(readableAlpha(cream, const [cream], 0.5), 1);
  });

  test('faded text and icons are readable on every page style', () async {
    final styles = <String, EntryStyle>{
      for (final t in await TemplateRepository().loadAll()) t.id: t.style,
      for (final MapEntry(key: id, value: color) in pageColors.entries)
        'colour $id': const EntryStyle().withBackground(PageBackground.color(color)),
      for (final id in pageGradients.keys)
        'gradient $id': const EntryStyle().withBackground(PageBackground.gradient(id)),
    };
    for (final MapEntry(key: id, value: style) in styles.entries) {
      final page = PageTextStyles.of(style);
      for (final (alpha, minimum) in [(0.5, minContrast), (0.75, minContrast)]) {
        expect(worstContrast(page, alpha, minimum), greaterThanOrEqualTo(minimum), reason: id);
      }
      expect(
        worstContrast(page, 0.4, minIconContrast),
        greaterThanOrEqualTo(minIconContrast),
        reason: '$id icons',
      );
    }
  });
}
