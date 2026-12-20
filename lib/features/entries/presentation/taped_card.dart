import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/page_fonts.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../l10n/l10n.dart';
import '../data/blocks.dart';
import '../data/entry.dart';
import 'mood.dart';
import 'page_background.dart';
import 'page_photo.dart';
import 'page_text_styles.dart';

/// A page as a small polaroid, taped in at a slight tilt.
class TapedCard extends StatelessWidget {
  const TapedCard({
    super.key,
    required this.entry,
    required this.pageNumber,
    required this.tilt,
    required this.onTap,
  });

  final Entry entry;
  final int? pageNumber;

  /// In radians.
  final double tilt;
  final VoidCallback onTap;

  static const width = 160.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final title = entry.title.trim().isEmpty ? l10n.untitled : entry.title.trim();
    final radius = BorderRadius.circular(6);

    return Transform.rotate(
      angle: tilt,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: const [
                BoxShadow(color: Color(0x141F2421), blurRadius: 14, offset: Offset(0, 6)),
              ],
            ),
            child: Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: BorderSide(color: colors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  width: width,
                  padding: const EdgeInsets.all(Space.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Picture(entry: entry),
                      const SizedBox(height: Space.sm),
                      Text(
                        title,
                        style: pageFontStyle(
                          entry.style.font,
                          fontSize: entry.style.font == 'Caveat' ? 22 : 17,
                          color: colors.ink,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              DateFormat.MMMEd(locale).format(entry.entryDate),
                              style: context.text.labelSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (pageNumber case final page?)
                            Text(
                              l10n.pageNumber(page),
                              style: scribbleStyle(colors.mutedInk, size: 15),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(left: 50, top: -8, child: WashiTape(angle: tilt < 0 ? -0.1 : 0.09)),
        ],
      ),
    );
  }
}

/// The cover photo, else the first photo, else the start of the page itself.
class _Picture extends StatelessWidget {
  const _Picture({required this.entry});

  final Entry entry;

  String? get _firstPhoto => [
    for (final b in entry.blocks)
      if (b is PhotoBlock && b.hasPhoto) b.photoId,
  ].firstOrNull;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = PageTextStyles.of(entry.style);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 84,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (entry.coverPhotoId ?? _firstPhoto case final cover?)
              PagePhoto(photoId: cover, label: context.l10n.coverPhoto)
            else ...[
              PageBackdrop(style: entry.style, scale: 0.5),
              Padding(
                padding: EdgeInsets.fromLTRB(10, entry.mood == null ? 10 : 36, 10, 0),
                child: Text(
                  entry.bodyText.replaceAll('\n', ' '),
                  style: styles.body.copyWith(fontSize: 13, height: 1.3),
                  textScaler: TextScaler.noScaling,
                  overflow: TextOverflow.fade,
                ),
              ),
            ],
            if (entry.mood case final mood?)
              Align(
                alignment: Alignment.topLeft,
                child: Container(
                  margin: const EdgeInsets.all(Space.sm),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(Radii.button),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const MoodDot(),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          moodLabel(context, mood),
                          semanticsLabel: context.l10n.moodSemantics(moodLabel(context, mood)),
                          style: context.text.labelSmall?.copyWith(fontSize: 11, color: colors.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
