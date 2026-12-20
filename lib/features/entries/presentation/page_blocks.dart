import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/blocks.dart';
import '../data/entry_style.dart';
import '../data/page_palette.dart';
import 'page_background.dart';
import 'page_photo.dart';
import 'page_text_styles.dart';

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
      ParagraphBlock(:final text) => Text(text, style: styles.body),
      HeadingBlock(:final text) => Text(text, style: styles.heading),
      PromptBlock(:final prompt, :final answer) => Padding(
        // Rounded up to a whole line, which leaves a gap before the next one.
        padding: const EdgeInsets.only(bottom: Space.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(prompt, style: styles.body.copyWith(fontWeight: FontWeight.w700)),
            if (answer.isNotEmpty) Text(answer, style: styles.body),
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
          if (label.isNotEmpty)
            Text(label, style: styles.body.copyWith(fontWeight: FontWeight.w700)),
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
              child: _photo(context, b, ink),
            ),
          ),
        ),
      ),
      UnknownBlock() => const SizedBox.shrink(),
    };
  }

  Widget _photo(BuildContext context, PhotoBlock photo, Color ink) {
    final radius = BorderRadius.circular(Radii.photo);
    if (!photo.hasPhoto) {
      return Container(
        height: 120,
        decoration: BoxDecoration(color: ink.withValues(alpha: 0.1), borderRadius: radius),
        child: Icon(Icons.photo_outlined, color: ink),
      );
    }
    final caption = photo.caption.trim();
    return Column(
      children: [
        ClipRRect(
          borderRadius: radius,
          child: PagePhoto(
            photoId: photo.photoId,
            label: caption.isEmpty ? context.l10n.photo : caption,
          ),
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: Space.xs),
          Text(caption, style: styles.caption, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}
