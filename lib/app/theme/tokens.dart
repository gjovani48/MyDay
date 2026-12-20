import 'package:material_ui/material_ui.dart';

/// MyDay's colours, one set for light and one for dark mode.
///
/// Read them in widgets with `context.colors`, e.g. `context.colors.charcoal`.
@immutable
class MyDayColors extends ThemeExtension<MyDayColors> {
  const MyDayColors({
    required this.paper,
    required this.dot,
    required this.surface,
    required this.ink,
    required this.mutedInk,
    required this.charcoal,
    required this.onCharcoal,
    required this.sageTint,
    required this.sage,
    required this.scribble,
    required this.honey,
    required this.alert,
    required this.line,
    required this.track,
  });

  /// App background.
  final Color paper;

  /// The faint dot grid on the background.
  final Color dot;

  /// Cards, sheets and the nav bar.
  final Color surface;

  /// Text.
  final Color ink;

  /// Dates, hints and captions.
  final Color mutedInk;

  /// Primary colour: main buttons, the New page button, selection.
  final Color charcoal;

  /// Text and icons on [charcoal].
  final Color onCharcoal;

  /// Highlighted cards, mood chips and the active tab.
  final Color sageTint;

  /// Text and icons on [sageTint], and the Saved state.
  final Color sage;

  /// Handwritten margin notes.
  final Color scribble;

  /// The sun, today and the highlighter.
  final Color honey;

  /// Delete and problems.
  final Color alert;

  /// Borders and dividers.
  final Color line;

  /// Parts still to come, such as days left in the week.
  final Color track;

  static const light = MyDayColors(
    paper: Color(0xFFF3F1EC),
    dot: Color(0xFFDCD7CC),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1F2421),
    mutedInk: Color(0xFF6A6E69),
    charcoal: Color(0xFF243029),
    onCharcoal: Color(0xFFFFFFFF),
    sageTint: Color(0xFFE3E8DD),
    sage: Color(0xFF4F6B52),
    scribble: Color(0xFF3A3F3B),
    honey: Color(0xFFD9A441),
    alert: Color(0xFFB3402A),
    line: Color(0xFFECE8E1),
    track: Color(0xFFE4DFD5),
  );

  static const dark = MyDayColors(
    paper: Color(0xFF161A18),
    dot: Color(0xFF2A302D),
    surface: Color(0xFF212624),
    ink: Color(0xFFEEF0EC),
    mutedInk: Color(0xFFA3A8A2),
    charcoal: Color(0xFFE3E8DD),
    onCharcoal: Color(0xFF1F2421),
    sageTint: Color(0xFF2E3A31),
    sage: Color(0xFFA9C2A9),
    scribble: Color(0xFFC9CDC7),
    honey: Color(0xFFD9A441),
    alert: Color(0xFFE8836E),
    line: Color(0xFF2C322F),
    track: Color(0xFF3A423E),
  );

  @override
  MyDayColors copyWith({
    Color? paper,
    Color? dot,
    Color? surface,
    Color? ink,
    Color? mutedInk,
    Color? charcoal,
    Color? onCharcoal,
    Color? sageTint,
    Color? sage,
    Color? scribble,
    Color? honey,
    Color? alert,
    Color? line,
    Color? track,
  }) => MyDayColors(
    paper: paper ?? this.paper,
    dot: dot ?? this.dot,
    surface: surface ?? this.surface,
    ink: ink ?? this.ink,
    mutedInk: mutedInk ?? this.mutedInk,
    charcoal: charcoal ?? this.charcoal,
    onCharcoal: onCharcoal ?? this.onCharcoal,
    sageTint: sageTint ?? this.sageTint,
    sage: sage ?? this.sage,
    scribble: scribble ?? this.scribble,
    honey: honey ?? this.honey,
    alert: alert ?? this.alert,
    line: line ?? this.line,
    track: track ?? this.track,
  );

  @override
  MyDayColors lerp(MyDayColors? other, double t) {
    if (other == null) return this;
    return MyDayColors(
      paper: Color.lerp(paper, other.paper, t)!,
      dot: Color.lerp(dot, other.dot, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      charcoal: Color.lerp(charcoal, other.charcoal, t)!,
      onCharcoal: Color.lerp(onCharcoal, other.onCharcoal, t)!,
      sageTint: Color.lerp(sageTint, other.sageTint, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      scribble: Color.lerp(scribble, other.scribble, t)!,
      honey: Color.lerp(honey, other.honey, t)!,
      alert: Color.lerp(alert, other.alert, t)!,
      line: Color.lerp(line, other.line, t)!,
      track: Color.lerp(track, other.track, t)!,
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
  static const double card = 20;

  /// Photos and small previews.
  static const double photo = 12;
  static const double sheet = 28;
  static const double button = 999;
}

/// Minimum size of anything tappable.
const double kTouchTarget = 48;

extension MyDayThemeContext on BuildContext {
  MyDayColors get colors => Theme.of(this).extension<MyDayColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
