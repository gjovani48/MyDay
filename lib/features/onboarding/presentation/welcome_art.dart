import 'package:material_ui/material_ui.dart';

import '../../../app/theme/page_fonts.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../app/widgets/sunrise.dart';
import '../../entries/data/page_palette.dart';

/// The pictures on the welcome tour, one per card. Each is drawn at 300 x 280
/// and scaled down to fit. Decoration only: hidden from screen readers.
class WelcomeArt extends StatelessWidget {
  const WelcomeArt(this.step, {super.key, required this.note});

  final int step;

  /// The margin note on the first card.
  final String note;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // A picture, not text to read: it keeps its size and is scaled as a whole.
    child: MediaQuery.withNoTextScaling(
      child: FittedBox(
        child: SizedBox(
          width: 300,
          height: 280,
          child: switch (step) {
            0 => _Sunrise(note),
            1 => const _Templates(),
            2 => const _Styles(),
            _ => const _Share(),
          },
        ),
      ),
    ),
  );
}

const _ink = Color(0xFF2B2A33);
const _shadow = [BoxShadow(color: Color(0x26000000), blurRadius: 24, offset: Offset(0, 10))];

/// A diary page: a coloured card with a tilt.
class _Page extends StatelessWidget {
  const _Page({
    required this.color,
    required this.child,
    this.width = 170,
    this.height = 236,
    this.angle = 0,
    this.dx = 0,
  });

  final int color;
  final Widget child;
  final double width;
  final double height;
  final double angle;
  final double dx;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(dx, 0),
    child: Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(color),
          borderRadius: BorderRadius.circular(14),
          boxShadow: _shadow,
        ),
        child: child,
      ),
    ),
  );
}

TextStyle _hand(double size, {Color color = _ink}) =>
    pageFontStyle('Caveat', fontSize: size, color: color, height: 1.25);

/// Card 1: the logo with honey rings, and a "Day 1" note.
class _Sunrise extends StatelessWidget {
  const _Sunrise(this.note);

  final String note;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      for (final (i, size) in [260.0, 200.0].indexed)
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: context.colors.honey.withValues(alpha: 0.25 + i * 0.2),
              width: 2,
            ),
          ),
        ),
      const MyDayLogo(size: 132),
      Positioned(right: 4, bottom: 24, child: MarginNote(note)),
    ],
  );
}

/// Card 2: three pages from different templates, fanned out.
class _Templates extends StatelessWidget {
  const _Templates();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      _Page(
        color: pageColors['blush']!,
        angle: -0.21,
        dx: -72,
        child: Text(
          'Dear future me,',
          style: pageFontStyle('Dancing Script', fontSize: 20, color: const Color(0xFF4A2530)),
        ),
      ),
      _Page(
        color: pageColors['night']!,
        angle: 0.17,
        dx: 72,
        child: Text(
          'Last night I dreamt',
          style: titleFontStyle('Playfair Display', fontSize: 18, color: const Color(0xFFF3EFE9)),
        ),
      ),
      _Page(
        color: pageColors['butter']!,
        width: 180,
        height: 250,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text('3 good things', style: _hand(28)),
            for (final line in ['1. Sunny walk', '2. Mum called', '3.'])
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFD9CDB8))),
                ),
                child: Text(line, style: _hand(20, color: const Color(0xFF5C574F))),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Card 3: a page with a cover, and the font and colour choices beside it.
class _Styles extends StatelessWidget {
  const _Styles();

  @override
  Widget build(BuildContext context) {
    const fonts = ['Caveat', 'Playfair Display', 'Special Elite'];
    const swatches = ['mint', 'sky', 'blush', 'night'];
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          left: 24,
          child: _Page(
            color: pageColors['mint']!,
            angle: -0.06,
            width: 176,
            height: 250,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 82,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF4C46B), Color(0xFFD9A441), Color(0xFF7C9A7E)],
                    ),
                  ),
                  alignment: Alignment.bottomCenter,
                  child: const HalfSun(width: 44),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sunday hike',
                  style: titleFontStyle('Playfair Display', fontSize: 19, color: _ink),
                ),
                const SizedBox(height: 4),
                Text('Up early, cold air, the best coffee at the top.', style: _hand(17)),
              ],
            ),
          ),
        ),
        Positioned(
          right: 12,
          top: 34,
          child: Column(
            spacing: 10,
            children: [
              for (final font in fonts)
                Container(
                  width: 74,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: font == fonts.first ? context.colors.charcoal : context.colors.line,
                      width: font == fonts.first ? 2 : 1,
                    ),
                    boxShadow: _shadow,
                  ),
                  child: Text(
                    'Aa',
                    style: pageFontStyle(font, fontSize: 22, color: context.colors.ink, height: 1),
                  ),
                ),
              Row(
                spacing: 6,
                children: [
                  for (final s in swatches.take(3))
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Color(pageColors[s]!),
                        shape: BoxShape.circle,
                        border: Border.all(color: context.colors.line),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Card 4: a page as a taped story, with a cloud backup badge.
class _Share extends StatelessWidget {
  const _Share();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    clipBehavior: Clip.none,
    children: [
      Transform.rotate(
        angle: -0.05,
        child: Container(
          width: 146,
          height: 260,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF243029),
            borderRadius: BorderRadius.circular(16),
            boxShadow: _shadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF4C46B), Color(0xFFD9A441)],
                  ),
                ),
                alignment: Alignment.bottomCenter,
                child: const HalfSun(width: 52),
              ),
              const SizedBox(height: 12),
              Text('"Best part:\nthe quiet."', style: _hand(19, color: const Color(0xFFF3F1EC))),
              const Spacer(),
              Text(
                'MyDay',
                style: TextStyle(
                  color: const Color(0xFFF3F1EC).withValues(alpha: 0.7),
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
      const Positioned(top: -6, child: WashiTape(width: 64, angle: 0.06)),
      Positioned(
        right: 30,
        bottom: 26,
        child: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: context.colors.sageTint,
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.surface, width: 4),
            boxShadow: _shadow,
          ),
          child: Icon(Icons.cloud_done_rounded, size: 32, color: context.colors.sage),
        ),
      ),
      Positioned(
        left: 34,
        top: 40,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: context.colors.honey,
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.surface, width: 4),
            boxShadow: _shadow,
          ),
          child: const Icon(Icons.ios_share_rounded, size: 26, color: Color(0xFF243029)),
        ),
      ),
    ],
  );
}
