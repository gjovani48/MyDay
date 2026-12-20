import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Builds the app theme: calm paper-coloured chrome, Playfair Display for
/// titles and Poppins for everything else.
abstract final class AppTheme {
  static ThemeData light() => _build(MyDayColors.light, Brightness.light);
  static ThemeData dark() => _build(MyDayColors.dark, Brightness.dark);

  static ThemeData _build(MyDayColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.coral,
      onPrimary: brightness == Brightness.light ? Colors.white : c.paper,
      secondary: c.sage,
      onSecondary: Colors.white,
      tertiary: c.honey,
      onTertiary: const Color(0xFF2B2A33),
      error: const Color(0xFFB3261E),
      onError: Colors.white,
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
          foregroundColor: c.ink,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(kTouchTarget, kTouchTarget),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: c.line),
        backgroundColor: c.surface,
        selectedColor: c.coral.withValues(alpha: 0.15),
        labelStyle: text.bodySmall?.copyWith(color: c.ink),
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
          borderSide: BorderSide(color: c.coral, width: 1.5),
        ),
        hintStyle: text.bodyMedium?.copyWith(color: c.mutedInk),
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }

  static TextTheme _textTheme(MyDayColors c) {
    TextStyle playfair(double size, double height, FontWeight weight) =>
        GoogleFonts.playfairDisplay(
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          color: c.ink,
        );
    TextStyle poppins(double size, double height, FontWeight weight, [Color? color]) =>
        GoogleFonts.poppins(
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          color: color ?? c.ink,
        );

    return TextTheme(
      // Display 32/40 bold, Title 24/32 semibold (Playfair Display).
      displaySmall: playfair(32, 40, FontWeight.w700),
      headlineSmall: playfair(24, 32, FontWeight.w600),
      // Heading 18/26 semibold (Poppins).
      titleMedium: poppins(18, 26, FontWeight.w600),
      titleSmall: poppins(16, 24, FontWeight.w600),
      // Body 16/24, Small 14/20.
      bodyLarge: poppins(16, 24, FontWeight.w400),
      bodyMedium: poppins(16, 24, FontWeight.w400),
      bodySmall: poppins(14, 20, FontWeight.w400, c.mutedInk),
      // Caption 12/16 medium.
      labelSmall: poppins(12, 16, FontWeight.w500, c.mutedInk),
      labelMedium: poppins(14, 20, FontWeight.w500),
      labelLarge: poppins(16, 24, FontWeight.w600),
    );
  }
}
