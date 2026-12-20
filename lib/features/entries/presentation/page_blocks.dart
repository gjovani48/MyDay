import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/blocks.dart';
import '../data/entry_style.dart';
import '../data/page_palette.dart';
import 'data_blocks.dart';
import 'page_background.dart';
import 'page_photo.dart';
import 'page_text_styles.dart';
import 'photo_frame.dart';

/// A page's blocks, read-only: for template previews and stories.
class PageBlocks extends StatelessWidget {
  const PageBlocks({
    super.key,
    required this.style,
    required this.blocks,
    required this.leftInset,
    required this.rightInset,
    this.maxPhotoWidth = double.infinity,
  });

  final EntryStyle style;
  final List<Block> blocks;

  /// How far the page extends beyond the text, for the ruled lines.
  final double leftInset;
  final double rightInset;

  /// Keeps photos in proportion when a long page is laid out extra wide.
  final double maxPhotoWidth;

  @override
  Widget build(BuildContext context) {
    final styles = PageTextStyles.of(style);
    final scaler = MediaQuery.textScalerOf(context);
    final lineHeight = styles.lineHeight(scaler);
    return CustomPaint(
      painter: style.background.texture == 'lined'
          ? RuledLinesPainter(
              textStyle: styles.body,
              textScaler: scaler,
              lineHeight: lineHeight,
              isLight: isLightColor(style.background.baseColor),
              leftInset: leftInset,
              rightInset: rightInset,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final block in blocks)
            SnapToLines(
              lineHeight: lineHeight,
              child: _BlockContent(
                block: block,
                styles: styles,
                lineHeight: lineHeight,
                maxPhotoWidth: maxPhotoWidth,
              ),
            ),
        ],
      ),
    );
  }
}

class _BlockContent extends StatelessWidget {
  const _BlockContent({
    required this.block,
    required this.styles,
    required this.lineHeight,
    required this.maxPhotoWidth,
  });

  final Block block;
  final PageTextStyles styles;
  final double lineHeight;
  final double maxPhotoWidth;

  @override
  Widget build(BuildContext context) {
    final ink = styles.body.color!;
    return switch (block) {
      ParagraphBlock(:final text) => Text(text, style: styles.body, textAlign: styles.align),
      HeadingBlock(:final text) => Text(text, style: styles.heading, textAlign: styles.align),
      PromptBlock(:final prompt, :final answer) => Padding(
        // Rounded up to a whole line, which leaves a gap before the next one.
        padding: const EdgeInsets.only(bottom: Space.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(prompt, style: styles.question, textAlign: styles.align),
            if (answer.isNotEmpty) Text(answer, style: styles.body, textAlign: styles.align),
          ],
        ),
      ),
      ChecklistBlock(:final items) => Column(
        children: [
          for (final item in items)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: lineHeight,
                  child: Icon(
                    item.checked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                    color: ink,
                    size: 22,
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(item.text, style: styles.body)),
              ],
            ),
        ],
      ),
      RatingBlock(:final label, :final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) Text(label, style: styles.question),
          Row(
            children: [
              for (var star = 1; star <= 5; star++)
                Icon(
                  star <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: ink,
                  size: 26,
                ),
            ],
          ),
        ],
      ),
      DividerBlock() => SizedBox(
        height: lineHeight,
        child: Center(child: Container(height: 1.5, color: ink.withValues(alpha: 0.3))),
      ),
      PhotoBlock b => Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxPhotoWidth),
            child: FractionallySizedBox(
              widthFactor: b.halfWidth ? 0.5 : 1,
              child: _photo(context, b),
            ),
          ),
        ),
      ),
      StatsBlock(:final items) => StatsLayout(
        styles: styles,
        count: items.length,
        value: (i) => Text(items[i].value.isEmpty ? '–' : items[i].value, style: styles.figure),
        label: (i) => Text(items[i].label, style: styles.label),
      ),
      TableBlock b => TableLayout(
        block: b,
        styles: styles,
        header: (c) => Text(b.columns[c], style: styles.label),
        cell: (r, c) => Text(b.cell(r, c), style: styles.body),
      ),
      HoursBlock b => HoursGrid(block: b, styles: styles),
      UnknownBlock() => const SizedBox.shrink(),
    };
  }

  Widget _photo(BuildContext context, PhotoBlock photo) {
    final caption = photo.caption.trim();
    final isPolaroid = photo.shape == PhotoShape.polaroid;
    return PhotoFrame(
      block: photo,
      photo: photo.hasPhoto
          ? PagePhoto(photoId: photo.photoId, label: caption.isEmpty ? context.l10n.photo : caption)
          : SampleScene(shape: photo.shape),
      caption: caption.isEmpty
          ? null
          : Text(
              caption,
              style: isPolaroid ? PhotoFrame.captionStyle : styles.caption,
              textAlign: TextAlign.center,
            ),
    );
  }
}
