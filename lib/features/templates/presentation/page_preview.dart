import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry_style.dart';
import '../../entries/presentation/page_background.dart';
import '../../entries/presentation/page_blocks.dart';
import '../../entries/presentation/page_design_art.dart';
import '../../entries/presentation/page_text_styles.dart';

/// A read-only look at a page, drawn at phone width and shrunk to fit.
class PagePreview extends StatelessWidget {
  const PagePreview({super.key, required this.style, required this.blocks, this.title = ''});

  final EntryStyle style;
  final List<Block> blocks;
  final String title;

  static const _pageWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    final styles = PageTextStyles.of(style);
    final page = PageBlocks(
      style: style,
      blocks: blocks,
      leftInset: Space.xxl,
      rightInset: Space.screen,
    );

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DesignBanner(style: style),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              Space.xxl,
                              Space.xl,
                              Space.screen,
                              0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (title.isNotEmpty) ...[
                                  Text(title, style: styles.title, textAlign: styles.align),
                                  const SizedBox(height: Space.md),
                                ],
                                page,
                              ],
                            ),
                          ),
                        ],
                      ),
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
}
