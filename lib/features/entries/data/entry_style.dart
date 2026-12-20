/// How a page looks: font, size, ink and paper.
///
/// Milestone 1 uses font, size, ink and lined paper. Milestone 2 adds the
/// style sheets, gradients, textures and photo backgrounds. Unknown keys are
/// kept in [extra] so a page styled by a newer version isn't damaged.
class EntryStyle {
  const EntryStyle({
    this.font = 'Caveat',
    this.fontSize = 22,
    this.ink = 0xFF2B2A33,
    this.paper = 'lined',
    this.extra = const {},
  });

  factory EntryStyle.fromJson(Map<String, dynamic> json) {
    const known = {'font', 'fontSize', 'ink', 'paper'};
    return EntryStyle(
      font: json['font'] as String? ?? 'Caveat',
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 22,
      ink: json['ink'] as int? ?? 0xFF2B2A33,
      paper: json['paper'] as String? ?? 'lined',
      extra: {
        for (final e in json.entries)
          if (!known.contains(e.key)) e.key: e.value,
      },
    );
  }

  /// One of the page fonts: Caveat, Dancing Script, Special Elite,
  /// Playfair Display, Poppins, Patrick Hand.
  final String font;
  final double fontSize;

  /// Ink colour as ARGB.
  final int ink;

  /// Paper texture: lined, dotted, grid, kraft or plain.
  final String paper;
  final Map<String, dynamic> extra;

  Map<String, dynamic> toJson() => {
    ...extra,
    'font': font,
    'fontSize': fontSize,
    'ink': ink,
    'paper': paper,
  };
}
