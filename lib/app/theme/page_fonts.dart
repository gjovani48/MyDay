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
];

/// Text style for a page font. Unknown names fall back to Caveat.
TextStyle pageFontStyle(
  String font, {
  required double fontSize,
  required Color color,
  FontWeight fontWeight = FontWeight.w400,
  double height = 1.5,
}) {
  final family = pageFonts.contains(font) ? font : 'Caveat';
  return GoogleFonts.getFont(
    family,
    fontSize: fontSize,
    color: color,
    fontWeight: fontWeight,
    height: height,
  );
}
