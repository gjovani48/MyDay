import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/sunrise.dart';
import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_style.dart';
import '../../entries/presentation/mood.dart';
import '../../entries/presentation/page_background.dart';
import '../../entries/presentation/page_blocks.dart';
import '../../entries/presentation/page_cover.dart';
import '../../entries/presentation/page_design_art.dart';
import '../../entries/presentation/page_photo.dart';
import '../../entries/presentation/page_text_styles.dart';
import '../application/story_capture.dart';
import '../data/story_content.dart';
import 'shrink_to_fit.dart';

/// Space kept clear at the top and bottom, where Instagram and Facebook draw
/// their own buttons.
const _safeArea = 60.0;

/// One story, always [storySize]. The phone's text size is ignored so the
/// image looks the same for everyone.
class StoryCanvas extends StatelessWidget {
  const StoryCanvas({super.key, required this.entry, required this.layout, required this.options});

  final Entry entry;
  final StoryLayout layout;
  final StoryOptions options;

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: storySize,
    child: MediaQuery(
      // Photos are decoded for the full-size image, not this phone's screen.
      data: MediaQuery.of(context)
          .copyWith(devicePixelRatio: storyPixelRatio, textScaler: TextScaler.noScaling),
      child: switch (layout) {
        StoryLayout.coverAndQuote => _CoverAndQuote(entry: entry, options: options),
        StoryLayout.fullPage => _FullPage(entry: entry, options: options),
        StoryLayout.collage => _Collage(entry: entry, options: options),
      },
    ),
  );
}

/// The photo like a polaroid on the page's own paper, with a honey day stamp,
/// the title and a line from the page.
class _CoverAndQuote extends StatelessWidget {
  const _CoverAndQuote({required this.entry, required this.options});

  final Entry entry;
  final StoryOptions options;

  @override
  Widget build(BuildContext context) {
    final photo = storyPhotos(entry).firstOrNull;
    final styles = PageTextStyles.of(entry.style);
    final quotes = storyQuotes(entry);
    final quote = quotes.isEmpty ? null : quotes[options.quoteIndex % quotes.length];
    final title = entry.title.trim();
    final stamp = options.showDate ? _DayStamp(day: dayOfYear(entry.entryDate)) : null;

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty)
          Text(
            title,
            style: styles.title.copyWith(fontSize: 38, height: 1.15),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        if (quote != null) ...[
          const SizedBox(height: Space.sm),
          Text(
            '“$quote”',
            // Long quotes are set smaller so they always fit.
            style: styles.body.copyWith(fontSize: quote.length > 90 ? 20 : 26, height: 1.25),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        PageBackdrop(style: entry.style),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, _safeArea),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: photo == null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.md),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (stamp != null) ...[stamp, const SizedBox(height: Space.xl)],
                            words,
                          ],
                        ),
                      )
                    : Stack(
                        clipBehavior: Clip.none,
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: PagePhoto(photoId: photo),
                          ),
                          if (stamp != null) Positioned(right: 6, bottom: -40, child: stamp),
                        ],
                      ),
              ),
              if (photo != null)
                Padding(
                  // Clear of the stamp, which hangs over the photo's edge.
                  padding: EdgeInsets.fromLTRB(
                    Space.md,
                    stamp == null ? Space.lg : Space.xxxl,
                    Space.md,
                    0,
                  ),
                  child: words,
                ),
              const SizedBox(height: Space.lg),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.md),
                child: _Footer(entry: entry, options: options, color: styles.body.color!),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "DAY 354" on a round honey stamp.
class _DayStamp extends StatelessWidget {
  const _DayStamp({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1F2421);
    return Transform.rotate(
      angle: 0.17,
      child: Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: MyDayColors.light.honey,
          border: Border.all(color: MyDayColors.light.paper, width: 4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.storyDayStamp,
              style: context.text.labelSmall!
                  .copyWith(color: ink, letterSpacing: 1)
                  .weight(FontWeight.w800),
            ),
            Text('$day', style: context.text.headlineSmall!.copyWith(color: ink, height: 1)),
          ],
        ),
      ),
    );
  }
}

class _FullPage extends StatelessWidget {
  const _FullPage({required this.entry, required this.options});

  final Entry entry;
  final StoryOptions options;

  @override
  Widget build(BuildContext context) {
    final styles = PageTextStyles.of(entry.style);
    final title = entry.title.trim();
    const left = Space.xxl, right = Space.xl;

    return Stack(
      fit: StackFit.expand,
      children: [
        PageBackdrop(style: entry.style),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: _safeArea),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ShrinkToFit(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (entry.coverPhotoId case final cover?) ...[
                        Center(
                          child: ConstrainedBox(
                            // A framed cover shrinks a little with a long
                            // page; an edge-to-edge one always fills it.
                            constraints: BoxConstraints(
                              maxWidth: entry.style.coverStyle == CoverStyle.full
                                  ? double.infinity
                                  : storySize.width * 1.4,
                            ),
                            child: PageCover(photoId: cover, frame: entry.style.coverStyle),
                          ),
                        ),
                        const SizedBox(height: Space.lg),
                      ] else
                        DesignBanner(style: entry.style),
                      Padding(
                        padding: const EdgeInsets.only(left: left, right: right),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (title.isNotEmpty) ...[
                              Text(title, style: styles.title, textAlign: styles.align),
                              const SizedBox(height: Space.sm),
                            ],
                            PageBlocks(
                              style: entry.style,
                              blocks: storyBlocks(entry),
                              leftInset: left,
                              rightInset: right,
                              maxPhotoWidth: storySize.width - left - right,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(left, Space.md, right, 0),
                child: _Footer(entry: entry, options: options, color: styles.body.color!),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Collage extends StatelessWidget {
  const _Collage({required this.entry, required this.options});

  final Entry entry;
  final StoryOptions options;

  @override
  Widget build(BuildContext context) {
    final styles = PageTextStyles.of(entry.style);
    final photos = storyPhotos(entry).take(4).toList();
    final title = entry.title.trim();

    Widget tile(String id) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(Space.xs),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: SizedBox.expand(child: PagePhoto(photoId: id)),
          ),
        ),
      ),
    );
    Widget row(List<String> ids, {int flex = 1}) => Expanded(
      flex: flex,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final id in ids) tile(id)],
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        PageBackdrop(style: entry.style),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, _safeArea, Space.xl, _safeArea),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty) ...[
                Text(
                  title,
                  style: styles.title.copyWith(fontSize: 30, height: 1.25),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: Space.md),
              ],
              Expanded(
                child: Column(
                  children: switch (photos) {
                    [final a, final b, final c, final d] => [
                      row([a, b]),
                      row([c, d]),
                    ],
                    [final a, final b, final c] => [
                      row([a], flex: 3),
                      row([b, c], flex: 2),
                    ],
                    _ => [
                      for (final id in photos) row([id]),
                    ],
                  },
                ),
              ),
              const SizedBox(height: Space.lg),
              _Footer(entry: entry, options: options, color: styles.body.color!),
            ],
          ),
        ),
      ],
    );
  }
}

/// Date, mood and the MyDay tag, each only if switched on.
class _Footer extends StatelessWidget {
  const _Footer({required this.entry, required this.options, required this.color});

  final Entry entry;
  final StoryOptions options;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final style = context.text.labelMedium!.copyWith(color: color, height: 1.4);
    final mood = options.showMood ? entry.mood : null;
    return Row(
      children: [
        Expanded(
          child: Text(
            [
              if (options.showDate) DateFormat.MMMEd(locale).format(entry.entryDate),
              if (mood != null) moodLabel(context, mood),
            ].join(' · '),
            style: style,
            maxLines: 2,
          ),
        ),
        if (options.showTag) ...[
          const HalfSun(width: 18),
          const SizedBox(width: 6),
          Text(context.l10n.appTitle, style: style.weight(FontWeight.w800)),
        ],
      ],
    );
  }
}
