import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry_style.dart';
import '../../entries/data/page_palette.dart';
import '../../entries/presentation/page_background.dart';
import '../../entries/presentation/page_text_styles.dart';

/// A read-only look at a page, drawn at phone width and shrunk to fit.
class PagePreview extends StatelessWidget {
  const PagePreview({super.key, required this.style, required this.blocks});

  final EntryStyle style;
  final List<Block> blocks;

  static const _pageWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    final styles = PageTextStyles.of(style);
    final lineHeight = styles.lineHeight(TextScaler.noScaling);
    Widget page = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in blocks)
          SnapToLines(lineHeight: lineHeight, child: _block(block, styles, lineHeight)),
      ],
    );
    if (style.background.texture == 'lined') {
      page = CustomPaint(
        painter: RuledLinesPainter(
          textStyle: styles.body,
          textScaler: TextScaler.noScaling,
          lineHeight: lineHeight,
          isLight: isLightColor(style.background.baseColor),
          leftInset: Space.xxl,
          rightInset: Space.screen,
        ),
        child: page,
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final scale = box.maxWidth / _pageWidth;
        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: _pageWidth,
            maxWidth: _pageWidth,
            minHeight: box.maxHeight / scale,
            maxHeight: box.maxHeight / scale,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topLeft,
              child: MediaQuery.withNoTextScaling(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageBackdrop(style: style),
                    // Long pages just run off the bottom.
                    SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(Space.xxl, Space.xl, Space.screen, 0),
                      child: page,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _block(Block block, PageTextStyles styles, double lineHeight) {
    final ink = styles.body.color!;
    return switch (block) {
      ParagraphBlock(:final text) => Text(text, style: styles.body),
      HeadingBlock(:final text) => Text(text, style: styles.heading),
      PromptBlock(:final prompt) => Padding(
        padding: EdgeInsets.only(bottom: lineHeight),
        child: Text(prompt, style: styles.body.copyWith(fontWeight: FontWeight.w700)),
      ),
      ChecklistBlock(:final items) => Column(
        children: [
          for (final item in items)
            Row(
              children: [
                Icon(Icons.check_box_outline_blank_rounded, color: ink, size: 22),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(item.text, style: styles.body)),
              ],
            ),
        ],
      ),
      RatingBlock(:final label) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: styles.body),
          Row(
            children: [
              for (var i = 0; i < 5; i++) Icon(Icons.star_outline_rounded, color: ink, size: 26),
            ],
          ),
        ],
      ),
      DividerBlock() => SizedBox(
        height: lineHeight,
        child: Center(child: Container(height: 1.5, color: ink.withValues(alpha: 0.3))),
      ),
      PhotoBlock(:final halfWidth) => Center(
        child: FractionallySizedBox(
          widthFactor: halfWidth ? 0.5 : 1,
          child: Container(
            height: 120,
            margin: const EdgeInsets.symmetric(vertical: Space.sm),
            decoration: BoxDecoration(
              color: ink.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Radii.card),
            ),
            child: Icon(Icons.photo_outlined, color: ink),
          ),
        ),
      ),
      UnknownBlock() => const SizedBox.shrink(),
    };
  }
}
