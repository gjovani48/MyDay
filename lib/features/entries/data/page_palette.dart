import 'dart:math';

/// The colours a page can use, and the maths that keeps its text readable.
/// Colours are ARGB ints so this file doesn't depend on Flutter.

/// Ink colours by id.
const pageInks = <String, int>{
  'ink': 0xFF2B2A33,
  'brick': 0xFF7A2E1F,
  'navy': 0xFF1F3A5F,
  'forest': 0xFF2F4A36,
  'plum': 0xFF4B2A5A,
  'brown': 0xFF5A3A1E,
  'cream': 0xFFFBF7F1,
  'butter': 0xFFF8E3B0,
};

/// Solid page colours by id.
const pageColors = <String, int>{
  'cream': 0xFFFFFDF8,
  'blush': 0xFFFBE4DD,
  'butter': 0xFFFFF0C9,
  'mint': 0xFFDFEBDD,
  'sky': 0xFFDCE8F2,
  'lavender': 0xFFE8DFF2,
  'night': 0xFF2B2A33,
  'forest': 0xFF24382B,
  'wine': 0xFF4A2530,
};

/// Gradients by id: top colour, bottom colour.
const pageGradients = <String, (int, int)>{
  'sunset': (0xFFFFD9C0, 0xFFFBB6B0),
  'dawn': (0xFFFDE7F0, 0xFFDCE8F9),
  'meadow': (0xFFE4F2D5, 0xFFBFE0D0),
  'ocean': (0xFFCDE9F2, 0xFFA9C9E8),
  'lilac': (0xFFEBDDF7, 0xFFC9C3EE),
  'midnight': (0xFF232144, 0xFF3F2F5C),
};

/// Paper textures. `plain` is a solid colour with nothing drawn on it.
const pageTextures = ['lined', 'dotted', 'grid', 'kraft'];

const kraftColor = 0xFFD9BC94;

/// Smallest text contrast allowed on a page (WCAG AA).
const minContrast = 4.5;

double _luminance(int argb) {
  double channel(int shift) {
    final c = ((argb >> shift) & 0xFF) / 255;
    return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0);
}

bool isLightColor(int argb) => _luminance(argb) > 0.4;

/// WCAG contrast between two opaque colours, from 1 (same) to 21.
double contrastRatio(int a, int b) {
  final la = _luminance(a), lb = _luminance(b);
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

bool isReadable(int ink, Iterable<int> backgrounds) =>
    backgrounds.every((b) => contrastRatio(ink, b) >= minContrast);

/// [ink] if it's readable on every colour in [backgrounds], otherwise dark or
/// cream ink, whichever stands out more.
int readableInk(int ink, Iterable<int> backgrounds) {
  if (isReadable(ink, backgrounds)) return ink;
  double worst(int candidate) => backgrounds.map((b) => contrastRatio(candidate, b)).reduce(min);
  final dark = pageInks['ink']!, light = pageInks['cream']!;
  return worst(dark) >= worst(light) ? dark : light;
}

/// Smallest contrast for icons and other marks that carry meaning (WCAG AA).
const minIconContrast = 3.0;

/// [ink] drawn at [alpha] over [background], as an opaque colour.
int blendInk(int ink, double alpha, int background) {
  int channel(int shift) {
    final f = (ink >> shift) & 0xFF, b = (background >> shift) & 0xFF;
    return (f * alpha + b * (1 - alpha)).round();
  }

  return 0xFF000000 | channel(16) << 16 | channel(8) << 8 | channel(0);
}

/// How see-through faded ink can be: [alpha], or less see-through when that
/// would make it hard to read on any colour in [backgrounds]. Hints, the
/// page number and ticked items stay lighter than writing, but readable.
double readableAlpha(
  int ink,
  Iterable<int> backgrounds,
  double alpha, {
  double minimum = minContrast,
}) {
  bool readable(double a) =>
      backgrounds.every((b) => contrastRatio(blendInk(ink, a, b), b) >= minimum);
  for (var a = alpha; a < 1; a += 0.05) {
    if (readable(a)) return a;
  }
  return 1;
}
