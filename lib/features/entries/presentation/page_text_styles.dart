import 'package:material_ui/material_ui.dart';

import '../../../app/theme/page_fonts.dart';
import '../data/blocks.dart';
import '../data/entry_style.dart';
import '../data/page_palette.dart';

/// Text styles for a page, from its font, size and ink.
///
/// Body, heading and title lines are all a whole number of [lineHeight]s
/// apart, so writing sits on the ruled lines.
class PageTextStyles {
  const PageTextStyles({
    required this.body,
    required this.heading,
    required this.title,
    required this.caption,
    required this.question,
    required this.figure,
    required this.label,
    this.align = TextAlign.start,
    this.backdrop = const [],
  });

  factory PageTextStyles.of(EntryStyle style) {
    final ink = Color(style.ink);
    TextStyle text(double scale, {FontWeight weight = FontWeight.w400, double lines = 1}) =>
        pageFontStyle(
          style.font,
          fontSize: style.fontSize * scale,
          color: ink,
          fontWeight: weight,
          height: lineSpacing * lines / scale,
        );
    final accent = Color(style.readableAccent);
    final size = style.fontSize;
    final titleFont = style.titleFont;
    // Designed pages use the app's font for numbers and labels, which stays
    // clear next to handwriting.
    final plain = titleFont == null ? style.font : 'Manrope';
    return PageTextStyles(
      backdrop: style.background.behindText(style.ink),
      align: style.centered ? TextAlign.center : TextAlign.start,
      body: text(1),
      question: text(1, weight: FontWeight.w700).copyWith(color: accent),
      figure: pageFontStyle(
        plain,
        fontSize: size * (titleFont == null ? 1.25 : 1.1),
        color: ink,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      label: pageFontStyle(
        plain,
        fontSize: titleFont == null ? size * 0.75 : 12,
        color: accent,
        height: 1.3,
      ),
      heading: titleFont == null
          ? text(1.25, weight: FontWeight.w700).copyWith(color: accent)
          : titleFontStyle(
              titleFont,
              fontSize: size * 1.2,
              color: accent,
              italic: style.titleItalic,
              height: lineSpacing / 1.2,
            ),
      title: titleFont == null
          ? text(1.6, weight: FontWeight.w700, lines: 1.35)
          : titleFontStyle(
              titleFont,
              fontSize: size * 1.6 * style.titleScale,
              color: ink,
              italic: style.titleItalic,
            ),
      caption: text(0.8, lines: 0.8),
    );
  }

  /// Line height as a multiple of the font size.
  static const double lineSpacing = 1.5;

  final TextStyle body;
  final TextStyle heading;
  final TextStyle title;
  final TextStyle caption;

  /// A template's question, above the answer.
  final TextStyle question;

  /// The large value in a [StatsBlock], and the small text under it.
  final TextStyle figure;
  final TextStyle label;

  final TextAlign align;

  /// Every colour the text can end up on (see [PageBackground.behindText]).
  final List<int> backdrop;

  /// The ink, faded to about [alpha] but never so far that it's hard to
  /// read: [minimum] is 4.5:1 for text, use [minIconContrast] for icons.
  Color faded(double alpha, {double minimum = minContrast}) {
    final ink = body.color!;
    if (backdrop.isEmpty) return ink.withValues(alpha: alpha);
    return ink.withValues(alpha: readableAlpha(ink.toARGB32(), backdrop, alpha, minimum: minimum));
  }

  /// Placeholder text, lighter than writing.
  TextStyle get hint => body.copyWith(color: faded(0.5));

  /// Distance between ruled lines, following the phone's text size setting.
  double lineHeight(TextScaler scaler) => scaler.scale(body.fontSize!) * lineSpacing;
}
