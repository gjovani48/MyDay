/// A designed page background: colours plus artwork, such as a film strip or
/// a night sky. Each premium template has one, with the same id. The artwork
/// itself is drawn in presentation/page_design_art.dart.
class PageDesign {
  const PageDesign(
    this.top,
    this.bottom, {
    this.panel,
    this.behind = const [],
    this.bannerHeight = 0,
  });

  /// The background runs from [top] to [bottom].
  final int top;
  final int bottom;

  /// A sheet of paper on top of the background, which the writing sits on.
  final int? panel;

  /// Other colours in the artwork that writing can end up on.
  final List<int> behind;

  /// Height of the picture above the title, or 0 if there isn't one. A cover
  /// photo takes its place.
  final double bannerHeight;

  /// Every colour the writing can end up on.
  List<int> get behindText => panel == null ? [top, bottom, ...behind] : [panel!];
}

/// Designs by id, in the order the picker shows them.
const pageDesigns = <String, PageDesign>{
  'golden-hour': PageDesign(0xFFF6E7D2, 0xFFE7B98F),
  'film-roll': PageDesign(0xFF151716, 0xFF151716),
  'pressed-flowers': PageDesign(0xFFF7F2E8, 0xFFF7F2E8, bannerHeight: 132),
  'swiss-grid': PageDesign(0xFFFFFFFF, 0xFFFFFFFF),
  'polaroid-wall': PageDesign(0xFFC9A27A, 0xFFC9A27A),
  'moon-journal': PageDesign(0xFF26305A, 0xFF0E1230, bannerHeight: 210),
  'slow-morning': PageDesign(0xFFEFE4D6, 0xFFEFE4D6),
  'cover-story': PageDesign(0xFF4A524D, 0xFF171D1A, behind: [0xFF3A443E, 0xFF2B342E]),
  'in-bloom': PageDesign(0xFFDDE3D7, 0xFFDDE3D7, bannerHeight: 230),
  'day-receipt': PageDesign(0xFFE8E4DC, 0xFFE8E4DC, panel: 0xFFFFFFFF, bannerHeight: 76),
  'adventure-ticket': PageDesign(0xFF24413A, 0xFF24413A, bannerHeight: 96),
  'mood-aura': PageDesign(0xFFF4EFEA, 0xFFF4EFEA, behind: [0xFFF3C6B5, 0xFFC9D6F0, 0xFFF2DFA7]),
  'dear-me': PageDesign(0xFFB9C4CF, 0xFFB9C4CF, panel: 0xFFFBF8F2, bannerHeight: 84),
  'bento-day': PageDesign(0xFFF3F1EC, 0xFFF3F1EC),
  'sunday-paper': PageDesign(0xFFF1ECE1, 0xFFF1ECE1, bannerHeight: 30),
  'linen-list': PageDesign(0xFFEFE8DB, 0xFFEFE8DB),
  'postcard': PageDesign(0xFFD7E1E4, 0xFFD7E1E4, panel: 0xFFFBF8F0, bannerHeight: 104),
  'duotone': PageDesign(0xFF566040, 0xFF3F4528, behind: [0xFF47452B]),
  'gratitude-bloom': PageDesign(0xFFFBF7F0, 0xFFFBF7F0, bannerHeight: 190),
  'day-in-colour': PageDesign(0xFFFFFFFF, 0xFFFFFFFF),
  'trail-log': PageDesign(0xFFEEF0E6, 0xFFFFFFFF, bannerHeight: 190),
  'run-splits': PageDesign(0xFF16181A, 0xFF16181A, behind: [0xFF6B3322]),
  'lift-log': PageDesign(0xFFF0ECE5, 0xFFF0ECE5),
  'ride-report': PageDesign(0xFFDCE6EA, 0xFFFFFFFF, bannerHeight: 190),
  'match-day': PageDesign(0xFF1E4D2B, 0xFF1E4D2B, behind: [0xFF255532]),
  'yoga-flow': PageDesign(0xFFF4E9EC, 0xFFEFE3DA),
  'recipe-card': PageDesign(0xFFF4EBDD, 0xFFF4EBDD, panel: 0xFFFFFDF8),
  'today-i-ate': PageDesign(0xFFEEF1E6, 0xFFEEF1E6, bannerHeight: 130),
  'table-for-two': PageDesign(0xFF3E3832, 0xFF231F1C, bannerHeight: 190),
  'bake-notes': PageDesign(0xFFFBF3E9, 0xFFFBF3E9, bannerHeight: 130),
};
