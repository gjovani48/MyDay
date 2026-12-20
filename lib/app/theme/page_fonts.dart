import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The fonts a page can be written in. All are bundled in assets/fonts.
const pageFonts = [
  'Caveat',
  'Dancing Script',
  'Special Elite',
  'Playfair Display',
  'Poppins',
  'Patrick Hand',
  'Cormorant Garamond',
  'Space Mono',
  'Homemade Apple',
  'Manrope',
];

/// The fonts titles can use, and the weight bundled for each. Some are only
/// for titles, so they aren't offered for writing.
const titleFonts = {
  'Bodoni Moda': FontWeight.w700,
  'Caveat': FontWeight.w700,
  'Cormorant Garamond': FontWeight.w700,
  'DM Serif Display': FontWeight.w400,
  'Homemade Apple': FontWeight.w400,
  'Italiana': FontWeight.w400,
  'Manrope': FontWeight.w800,
  'Playfair Display': FontWeight.w700,
  'Space Mono': FontWeight.w700,
  'Syne': FontWeight.w800,
};

/// Text style for a page font. Unknown names fall back to Caveat.
TextStyle pageFontStyle(
  String font, {
  required double fontSize,
  required Color color,
  FontWeight fontWeight = FontWeight.w400,
  double height = 1.5,
}) => GoogleFonts.getFont(
  pageFonts.contains(font) ? font : 'Caveat',
  fontSize: fontSize,
  color: color,
  fontWeight: fontWeight,
  height: height,
);

/// Text style for a title font, in the weight that's bundled.
TextStyle titleFontStyle(
  String font, {
  required double fontSize,
  required Color color,
  bool italic = false,
  double height = 1.15,
}) {
  final family = titleFonts.containsKey(font) ? font : 'Caveat';
  return GoogleFonts.getFont(
    family,
    fontSize: fontSize,
    color: color,
    // Cormorant's italic is bundled in a lighter weight.
    fontWeight: italic && family == 'Cormorant Garamond' ? FontWeight.w500 : titleFonts[family],
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    height: height,
  );
}
