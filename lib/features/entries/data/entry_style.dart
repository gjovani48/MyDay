import 'page_designs.dart';
import 'page_palette.dart';

enum BackgroundKind { color, gradient, paper, photo, design }

/// What a page is written on: a colour, a gradient, textured paper, one of the
/// designs with artwork, or the user's own photo.
class PageBackground {
  const PageBackground.color(this.color)
    : kind = BackgroundKind.color,
      gradient = null,
      texture = null,
      designId = null,
      photoId = null;

  const PageBackground.gradient(String this.gradient)
    : kind = BackgroundKind.gradient,
      color = 0xFFFFFDF8,
      texture = null,
      designId = null,
      photoId = null;

  const PageBackground.paper(String this.texture, {this.color = 0xFFFFFDF8})
    : kind = BackgroundKind.paper,
      gradient = null,
      designId = null,
      photoId = null;

  const PageBackground.photo(String this.photoId)
    : kind = BackgroundKind.photo,
      color = 0xFFFFFDF8,
      gradient = null,
      designId = null,
      texture = null;

  const PageBackground.design(String this.designId)
    : kind = BackgroundKind.design,
      color = 0xFFFFFDF8,
      gradient = null,
      texture = null,
      photoId = null;

  /// Anything missing or unknown falls back to lined paper.
  factory PageBackground.fromJson(Map<String, dynamic> json) {
    final color = json['color'] as int? ?? pageColors['cream']!;
    final gradient = json['gradient'];
    final texture = json['texture'];
    final photoId = json['photoId'];
    final design = json['design'];
    return switch (json['kind']) {
      'color' => PageBackground.color(color),
      'gradient' when pageGradients.containsKey(gradient) => PageBackground.gradient(
        gradient as String,
      ),
      'paper' when pageTextures.contains(texture) => PageBackground.paper(
        texture as String,
        color: color,
      ),
      'design' when pageDesigns.containsKey(design) => PageBackground.design(design as String),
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

  /// Key into [pageDesigns].
  final String? designId;

  PageDesign? get design => pageDesigns[designId];

  /// The colour behind everything, also used for the editor's top bar.
  int get baseColor => switch (kind) {
    BackgroundKind.gradient => pageGradients[gradient]!.$1,
    BackgroundKind.design => design!.panel ?? design!.top,
    BackgroundKind.paper when texture == 'kraft' => kraftColor,
    _ => color,
  };

  /// Every colour the text can end up on. A photo can be any colour, so it
  /// gets a see-through veil (see [photoVeil]) and these are its extremes.
  List<int> behindText(int ink) => switch (kind) {
    BackgroundKind.gradient => [pageGradients[gradient]!.$1, pageGradients[gradient]!.$2],
    BackgroundKind.design => design!.behindText,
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
    'design': ?designId,
  };

  @override
  bool operator ==(Object other) =>
      other is PageBackground &&
      other.kind == kind &&
      other.color == color &&
      other.gradient == gradient &&
      other.texture == texture &&
      other.photoId == photoId &&
      other.designId == designId;

  @override
  int get hashCode => Object.hash(kind, color, gradient, texture, photoId, designId);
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
    this.titleFont,
    this.titleItalic = false,
    this.titleScale = 1,
    this.accent,
    this.centered = false,
    this.extra = const {},
  });

  factory EntryStyle.fromJson(Map<String, dynamic> json) {
    // `paper` was the only background before milestone 2; lined was its only
    // value, which is also the default background.
    const known = {
      'font', 'fontSize', 'ink', 'paper', 'background', 'coverStyle', //
      'titleFont', 'titleItalic', 'titleScale', 'accent', 'centered',
    };
    return EntryStyle(
      font: json['font'] as String? ?? 'Caveat',
      fontSize: ((json['fontSize'] as num?)?.toDouble() ?? 22).clamp(minFontSize, maxFontSize),
      ink: json['ink'] as int? ?? 0xFF2B2A33,
      background: PageBackground.fromJson(
        (json['background'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      coverStyle: CoverStyle.values.asNameMap()[json['coverStyle']] ?? CoverStyle.full,
      titleFont: json['titleFont'] as String?,
      titleItalic: json['titleItalic'] as bool? ?? false,
      titleScale: ((json['titleScale'] as num?)?.toDouble() ?? 1).clamp(0.5, 2.5),
      accent: json['accent'] as int?,
      centered: json['centered'] as bool? ?? false,
      extra: {
        for (final e in json.entries)
          if (!known.contains(e.key)) e.key: e.value,
      },
    );
  }

  static const double minFontSize = 14;
  static const double maxFontSize = 34;

  /// One of the page fonts, see app/theme/page_fonts.dart.
  final String font;
  final double fontSize;

  /// Ink colour as ARGB.
  final int ink;
  final PageBackground background;
  final CoverStyle coverStyle;

  /// A different font for the title and headings, set by designed templates.
  final String? titleFont;
  final bool titleItalic;

  /// Makes the title larger or smaller than usual.
  final double titleScale;

  /// Colour for headings, questions and labels. Null uses the ink.
  final int? accent;

  /// Whether writing is centred instead of starting at the left.
  final bool centered;
  final Map<String, dynamic> extra;

  EntryStyle copyWith({
    double? fontSize,
    int? ink,
    PageBackground? background,
    CoverStyle? coverStyle,
  }) => EntryStyle(
    font: font,
    fontSize: fontSize ?? this.fontSize,
    ink: ink ?? this.ink,
    background: background ?? this.background,
    coverStyle: coverStyle ?? this.coverStyle,
    titleFont: titleFont,
    titleItalic: titleItalic,
    titleScale: titleScale,
    accent: accent,
    centered: centered,
    extra: extra,
  );

  /// Writes the whole page in [font], the title included.
  EntryStyle withFont(String font) => EntryStyle(
    font: font,
    fontSize: fontSize,
    ink: ink,
    background: background,
    coverStyle: coverStyle,
    accent: accent,
    centered: centered,
    extra: extra,
  );

  /// Changes the background, and the ink too if it would be hard to read.
  EntryStyle withBackground(PageBackground background) =>
      copyWith(background: background, ink: readableInk(ink, background.behindText(ink)));

  /// [accent] if it's readable on this background, otherwise the ink.
  int get readableAccent => switch (accent) {
    final accent? when isReadable(accent, background.behindText(ink)) => accent,
    _ => ink,
  };

  /// The parts of this style that suit any page, for "Save as my default
  /// style": font, size, ink, background and cover frame. A designed
  /// template's title font, accent, centring and artwork stay with it, and a
  /// background photo belongs to its own page, so those fall back to lined
  /// paper (with the ink made readable on it).
  EntryStyle asDefault() {
    final plain = EntryStyle(
      font: font,
      fontSize: fontSize,
      ink: ink,
      background: background,
      coverStyle: coverStyle,
    );
    return switch (background.kind) {
      BackgroundKind.photo ||
      BackgroundKind.design => plain.withBackground(const PageBackground.paper('lined')),
      _ => plain,
    };
  }

  Map<String, dynamic> toJson() => {
    ...extra,
    'font': font,
    'fontSize': fontSize,
    'ink': ink,
    'background': background.toJson(),
    'coverStyle': coverStyle.name,
    'titleFont': ?titleFont,
    if (titleItalic) 'titleItalic': true,
    if (titleScale != 1) 'titleScale': titleScale,
    'accent': ?accent,
    if (centered) 'centered': true,
  };
}
