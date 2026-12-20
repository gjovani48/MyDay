import 'package:material_ui/material_ui.dart';

/// MyDay's colours, one set for light and one for dark mode.
///
/// Read them in widgets with `context.colors`, e.g. `context.colors.coral`.
@immutable
class MyDayColors extends ThemeExtension<MyDayColors> {
  const MyDayColors({
    required this.paper,
    required this.surface,
    required this.ink,
    required this.mutedInk,
    required this.coral,
    required this.sage,
    required this.honey,
    required this.line,
  });

  /// App background.
  final Color paper;

  /// Cards and sheets.
  final Color surface;

  /// Text.
  final Color ink;
  final Color mutedInk;

  /// Primary colour: buttons, the New entry button, selection.
  final Color coral;

  /// Success, the Saved tick.
  final Color sage;

  /// Today and the streak.
  final Color honey;

  /// Borders and page lines.
  final Color line;

  static const light = MyDayColors(
    paper: Color(0xFFFBF7F1),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF2B2A33),
    mutedInk: Color(0xFF6B6875),
    coral: Color(0xFFC2513C),
    sage: Color(0xFF5E7A64),
    honey: Color(0xFFF2C14E),
    line: Color(0xFFE9E2D8),
  );

  static const dark = MyDayColors(
    paper: Color(0xFF1D1B22),
    surface: Color(0xFF27252D),
    ink: Color(0xFFF3EFE9),
    mutedInk: Color(0xFFA9A5B1),
    coral: Color(0xFFE8836E),
    sage: Color(0xFF8FAE95),
    honey: Color(0xFFF2C14E),
    line: Color(0xFF3A3742),
  );

  @override
  MyDayColors copyWith({
    Color? paper,
    Color? surface,
    Color? ink,
    Color? mutedInk,
    Color? coral,
    Color? sage,
    Color? honey,
    Color? line,
  }) {
    return MyDayColors(
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      coral: coral ?? this.coral,
      sage: sage ?? this.sage,
      honey: honey ?? this.honey,
      line: line ?? this.line,
    );
  }

  @override
  MyDayColors lerp(MyDayColors? other, double t) {
    if (other == null) return this;
    return MyDayColors(
      paper: Color.lerp(paper, other.paper, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      honey: Color.lerp(honey, other.honey, t)!,
      line: Color.lerp(line, other.line, t)!,
    );
  }
}

/// Spacing scale. Use these instead of raw numbers.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Left and right margin of every screen.
  static const double screen = 20;
}

abstract final class Radii {
  static const double card = 12;
  static const double sheet = 24;
  static const double button = 999;
}

/// Minimum size of anything tappable.
const double kTouchTarget = 48;

extension MyDayThemeContext on BuildContext {
  MyDayColors get colors => Theme.of(this).extension<MyDayColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
