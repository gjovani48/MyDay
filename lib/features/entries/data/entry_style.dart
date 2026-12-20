import 'page_palette.dart';

enum BackgroundKind { color, gradient, paper, photo }

/// What a page is written on: a colour, a gradient, textured paper or the
/// user's own photo.
class PageBackground {
  const PageBackground.color(this.color)
    : kind = BackgroundKind.color,
      gradient = null,
      texture = null,
      photoId = null;

  const PageBackground.gradient(String this.gradient)
    : kind = BackgroundKind.gradient,
      color = 0xFFFFFDF8,
      texture = null,
      photoId = null;

  const PageBackground.paper(String this.texture, {this.color = 0xFFFFFDF8})
    : kind = BackgroundKind.paper,
      gradient = null,
      photoId = null;

  const PageBackground.photo(String this.photoId)
    : kind = BackgroundKind.photo,
      color = 0xFFFFFDF8,
      gradient = null,
      texture = null;

  /// Anything missing or unknown falls back to lined paper.
  factory PageBackground.fromJson(Map<String, dynamic> json) {
    final color = json['color'] as int? ?? pageColors['cream']!;
    final gradient = json['gradient'];
    final texture = json['texture'];
    final photoId = json['photoId'];
    return switch (json['kind']) {
      'color' => PageBackground.color(color),
      'gradient' when pageGradients.containsKey(gradient) => PageBackground.gradient(
        gradient as String,
      ),
      'paper' when pageTextures.contains(texture) => PageBackground.paper(
        texture as String,
        color: color,
      ),
      'photo' when photoId is String => PageBackground.photo(photoId),
      _ => const PageBackground.paper('lined'),
    };
  }

  final BackgroundKind kind;
  final int color;

  /// Key into [pageGradients].
  final String? gradient;

  /// One of [pageTextures].
  final String? texture;
  final String? photoId;

  /// The colour behind everything, also used for the editor's top bar.
  int get baseColor => switch (kind) {
    BackgroundKind.gradient => pageGradients[gradient]!.$1,
    BackgroundKind.paper when texture == 'kraft' => kraftColor,
    _ => color,
  };

  /// Every colour the text can end up on. A photo can be any colour, so it
  /// gets a see-through veil (see [photoVeil]) and these are its extremes.
  List<int> behindText(int ink) => switch (kind) {
    BackgroundKind.gradient => [pageGradients[gradient]!.$1, pageGradients[gradient]!.$2],
    BackgroundKind.photo =>
      isLightColor(ink) ? const [0xFF000000, 0xFF4D4D4D] : const [0xFFBFBFBF, 0xFFFFFFFF],
    _ => [baseColor],
  };

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    if (kind == BackgroundKind.color || kind == BackgroundKind.paper) 'color': color,
    'gradient': ?gradient,
    'texture': ?texture,
    'photoId': ?photoId,
  };

  @override
  bool operator ==(Object other) =>
      other is PageBackground &&
      other.kind == kind &&
      other.color == color &&
      other.gradient == gradient &&
      other.texture == texture &&
      other.photoId == photoId;

  @override
  int get hashCode => Object.hash(kind, color, gradient, texture, photoId);
}

/// The veil drawn over a background photo so writing stays readable: dark
/// under light ink, light under dark ink. Matches [PageBackground.behindText].
int photoVeil(int ink) => isLightColor(ink) ? 0xB3000000 : 0xBFFFFFFF;

/// How the cover photo is framed.
enum CoverStyle { full, rounded, polaroid }

/// How a page looks: font, size, ink, background and cover frame.
///
/// Unknown keys are kept in [extra] so a page styled by a newer version of
/// the app isn't damaged by this one.
class EntryStyle {
  const EntryStyle({
    this.font = 'Caveat',
    this.fontSize = 22,
    this.ink = 0xFF2B2A33,
    this.background = const PageBackground.paper('lined'),
    this.coverStyle = CoverStyle.polaroid,
    this.extra = const {},
  });

  factory EntryStyle.fromJson(Map<String, dynamic> json) {
    // `paper` was the only background before milestone 2; lined was its only
    // value, which is also the default background.
    const known = {'font', 'fontSize', 'ink', 'paper', 'background', 'coverStyle'};
    return EntryStyle(
      font: json['font'] as String? ?? 'Caveat',
      fontSize: ((json['fontSize'] as num?)?.toDouble() ?? 22).clamp(minFontSize, maxFontSize),
      ink: json['ink'] as int? ?? 0xFF2B2A33,
      background: PageBackground.fromJson(
        (json['background'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      coverStyle: CoverStyle.values.asNameMap()[json['coverStyle']] ?? CoverStyle.full,
      extra: {
        for (final e in json.entries)
          if (!known.contains(e.key)) e.key: e.value,
      },
    );
  }

  static const double minFontSize = 14;
  static const double maxFontSize = 34;

  /// One of the page fonts: Caveat, Dancing Script, Special Elite,
  /// Playfair Display, Poppins, Patrick Hand.
  final String font;
  final double fontSize;

  /// Ink colour as ARGB.
  final int ink;
  final PageBackground background;
  final CoverStyle coverStyle;
  final Map<String, dynamic> extra;

  EntryStyle copyWith({String? font, double? fontSize, int? ink, CoverStyle? coverStyle}) =>
      EntryStyle(
        font: font ?? this.font,
        fontSize: fontSize ?? this.fontSize,
        ink: ink ?? this.ink,
        background: background,
        coverStyle: coverStyle ?? this.coverStyle,
        extra: extra,
      );

  /// Changes the background, and the ink too if it would be hard to read.
  EntryStyle withBackground(PageBackground background) => EntryStyle(
    font: font,
    fontSize: fontSize,
    ink: readableInk(ink, background.behindText(ink)),
    background: background,
    coverStyle: coverStyle,
    extra: extra,
  );

  Map<String, dynamic> toJson() => {
    ...extra,
    'font': font,
    'fontSize': fontSize,
    'ink': ink,
    'background': background.toJson(),
    'coverStyle': coverStyle.name,
  };
}
