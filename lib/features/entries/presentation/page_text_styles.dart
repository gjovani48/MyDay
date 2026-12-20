import 'package:material_ui/material_ui.dart';

import '../../../app/theme/page_fonts.dart';
import '../data/entry_style.dart';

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
    return PageTextStyles(
      body: text(1),
      heading: text(1.25, weight: FontWeight.w700),
      title: text(1.6, weight: FontWeight.w700, lines: 1.35),
      caption: text(0.8, lines: 0.8),
    );
  }

  /// Line height as a multiple of the font size.
  static const double lineSpacing = 1.5;

  final TextStyle body;
  final TextStyle heading;
  final TextStyle title;
  final TextStyle caption;

  TextStyle get hint => body.copyWith(color: body.color!.withValues(alpha: 0.5));

  /// Distance between ruled lines, following the phone's text size setting.
  double lineHeight(TextScaler scaler) => scaler.scale(body.fontSize!) * lineSpacing;
}
