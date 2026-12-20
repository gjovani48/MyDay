import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Builds the app theme: quiet paper-coloured chrome, with Manrope for
/// all app text. Pages use the font their writer picked.
abstract final class AppTheme {
  static ThemeData light() => _build(MyDayColors.light, Brightness.light);
  static ThemeData dark() => _build(MyDayColors.dark, Brightness.dark);

  static ThemeData _build(MyDayColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.charcoal,
      onPrimary: c.onCharcoal,
      secondaryContainer: c.sageTint,
      onSecondaryContainer: c.sage,
      secondary: c.sage,
      onSecondary: c.surface,
      tertiary: c.honey,
      onTertiary: const Color(0xFF1F2421),
      error: c.alert,
      onError: c.surface,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.mutedInk,
      outline: c.line,
      outlineVariant: c.line,
    );

    final text = _textTheme(c);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.paper,
      textTheme: text,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.paper,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
          side: BorderSide(color: c.line),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.charcoal,
          foregroundColor: c.onCharcoal,
          minimumSize: const Size(kTouchTarget, kTouchTarget),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(kTouchTarget, kTouchTarget),
          shape: const StadiumBorder(),
          side: BorderSide(color: c.line),
          backgroundColor: c.surface,
          foregroundColor: c.ink,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(kTouchTarget, kTouchTarget),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: c.line),
        backgroundColor: c.surface,
        selectedColor: c.sageTint,
        labelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.button),
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.button),
          borderSide: BorderSide(color: c.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.button),
          borderSide: BorderSide(color: c.charcoal, width: 1.5),
        ),
        hintStyle: text.bodyMedium?.copyWith(color: c.mutedInk),
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.charcoal,
        contentTextStyle: text.bodySmall?.copyWith(color: c.onCharcoal),
      ),
    );
  }

  static TextTheme _textTheme(MyDayColors c) {
    TextStyle manrope(double size, double height, FontWeight weight, {Color? color}) =>
        GoogleFonts.manrope(
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          color: color ?? c.ink,
          // Large bold text looks better set slightly tighter.
          letterSpacing: size >= 18 ? -size * 0.02 : 0,
        );

    return TextTheme(
      displaySmall: manrope(34, 40, FontWeight.w800),
      headlineSmall: manrope(26, 32, FontWeight.w800),
      titleMedium: manrope(18, 26, FontWeight.w700),
      titleSmall: manrope(16, 24, FontWeight.w700),
      bodyLarge: manrope(16, 24, FontWeight.w400),
      bodyMedium: manrope(16, 24, FontWeight.w400),
      bodySmall: manrope(14, 20, FontWeight.w500, color: c.mutedInk),
      labelSmall: manrope(12, 16, FontWeight.w500, color: c.mutedInk),
      labelMedium: manrope(14, 20, FontWeight.w600),
      labelLarge: manrope(16, 24, FontWeight.w700),
    );
  }
}

extension AppTextWeight on TextStyle {
  /// This app text in another weight. `copyWith(fontWeight:)` isn't enough:
  /// each bundled weight is a font of its own.
  TextStyle weight(FontWeight weight) => GoogleFonts.manrope(textStyle: this, fontWeight: weight);
}

/// The handwriting used for margin notes and page numbers.
TextStyle scribbleStyle(Color color, {double size = 20, FontWeight weight = FontWeight.w400}) =>
    GoogleFonts.caveat(fontSize: size, height: 1.05, color: color, fontWeight: weight);
