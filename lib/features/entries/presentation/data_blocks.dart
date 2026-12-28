import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/blocks.dart';
import 'page_text_styles.dart';

/// Lays out a [StatsBlock]. The editor fills it with text fields, previews and
/// stories with plain text.
class StatsLayout extends StatelessWidget {
  const StatsLayout({
    super.key,
    required this.styles,
    required this.count,
    required this.value,
    required this.label,
    this.tilePadding = const EdgeInsets.symmetric(horizontal: 10, vertical: Space.sm),
  });

  final PageTextStyles styles;
  final int count;

  /// Room inside each tile. The editor leaves out the top and bottom, as its
  /// fields are tall enough to tap.
  final EdgeInsets tilePadding;
  final Widget Function(int index) value;
  final Widget Function(int index) label;

  @override
  Widget build(BuildContext context) {
    final perRow = count == 4 || count == 2 ? 2 : 3;
    final ink = styles.body.color!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Column(
        spacing: Space.sm,
        children: [
          for (var start = 0; start < count; start += perRow)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.sm,
                children: [
                  for (var i = start; i < start + perRow && i < count; i++)
                    Expanded(
                      child: Container(
                        padding: tilePadding,
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(Radii.photo),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [value(i), label(i)],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Lays out a [TableBlock], in the same way.
class TableLayout extends StatelessWidget {
  const TableLayout({
    super.key,
    required this.block,
    required this.styles,
    required this.header,
    required this.cell,
  });

  final TableBlock block;
  final PageTextStyles styles;
  final Widget Function(int column) header;
  final Widget Function(int row, int column) cell;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: styles.body.color!.withValues(alpha: 0.2));
    Widget row(Widget Function(int column) child) => Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(border: Border(bottom: line)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.sm,
        children: [
          for (var c = 0; c < block.columns.length; c++)
            Expanded(flex: block.widthOf(c), child: child(c)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Column(
        children: [row(header), for (var r = 0; r < block.rows.length; r++) row((c) => cell(r, c))],
      ),
    );
  }
}

/// The colour of each feeling in an [HoursBlock], from 1.
const _hourColors = [
  Color(0xFF2C3550),
  Color(0xFFF2DFA7),
  Color(0xFFCFE3CF),
  Color(0xFFC9D6F0),
  Color(0xFFF3C6B5),
  Color(0xFF8E97C4),
];

/// A day as 24 coloured squares, with what the colours mean underneath.
class HoursGrid extends StatelessWidget {
  const HoursGrid({super.key, required this.block, required this.styles, this.onTapHour});

  final HoursBlock block;
  final PageTextStyles styles;

  /// Null when the page is only being looked at.
  final ValueChanged<int>? onTapHour;

  static const _perRow = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = styles.body.color!;
    final names = [
      l10n.hourAsleep,
      l10n.hourBright,
      l10n.hourCalm,
      l10n.hourFocused,
      l10n.hourLoved,
      l10n.hourWindingDown,
    ];
    final moods = block.moods;

    Widget square(int hour) {
      final mood = moods[hour];
      final color = mood == 0 ? null : _hourColors[mood - 1];
      final onColor = color == null
          ? ink
          : color.computeLuminance() > 0.3
          ? const Color(0xFF1F2421)
          : Colors.white;
      final onTap = onTapHour == null ? null : () => onTapHour!(hour);
      return Semantics(
        button: onTap != null,
        label: l10n.hourSemantics(hour, mood == 0 ? l10n.hourNone : names[mood - 1]),
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 44,
            margin: const EdgeInsets.all(2),
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(9),
              border: color == null ? Border.all(color: ink.withValues(alpha: 0.3)) : null,
            ),
            child: Text(
              '$hour',
              style: styles.label.copyWith(fontSize: 10, height: 1, color: onColor),
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var start = 0; start < 24; start += _perRow)
            Row(
              children: [for (var h = start; h < start + _perRow; h++) Expanded(child: square(h))],
            ),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.md,
            runSpacing: Space.xs,
            children: [
              for (final (i, name) in names.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _hourColors[i],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Text(name, style: styles.label),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
