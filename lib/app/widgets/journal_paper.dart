import 'dart:math';
import 'dart:ui' show PointMode;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';

/// The app's background: off-white paper with a faint dot grid.
class DotGridPaper extends StatelessWidget {
  const DotGridPaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.paper,
    child: CustomPaint(
      painter: _DotGridPainter(context.colors.dot),
      // Scrolling in front of the dots shouldn't redraw them.
      child: RepaintBoundary(child: child),
    ),
  );
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter(this.color);

  final Color color;

  static const _gap = 18.0;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPoints(
    PointMode.points,
    [
      for (var y = _gap; y < size.height; y += _gap)
        for (var x = _gap; x < size.width; x += _gap) Offset(x, y),
    ],
    Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(_DotGridPainter old) => old.color != color;
}

/// A strip of see-through honey tape, holding down a photo or card.
class WashiTape extends StatelessWidget {
  const WashiTape({super.key, this.width = 58, this.angle = -0.1});

  final double width;

  /// Tilt in radians.
  final double angle;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Transform.rotate(
      angle: angle,
      child: CustomPaint(size: Size(width, 18), painter: const _TapePainter()),
    ),
  );
}

class _TapePainter extends CustomPainter {
  const _TapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0x8CD9A441));
    final stripe = Paint()..color = const Color(0x40FFFFFF);
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawRect(Rect.fromLTWH(x, 0, min(4, size.width - x), size.height), stripe);
    }
  }

  @override
  bool shouldRepaint(_TapePainter old) => false;
}

/// A charcoal ribbon bookmark with a notched end.
class RibbonBookmark extends StatelessWidget {
  const RibbonBookmark({super.key, this.height = 58});

  final double height;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(size: Size(16, height), painter: _RibbonPainter(context.colors.charcoal)),
  );
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height - 7)
      ..lineTo(0, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_RibbonPainter old) => old.color != color;
}

/// A small line of muted text after a tiny sunrise: Home's date and Journal's
/// page count.
class SunriseCaption extends StatelessWidget {
  const SunriseCaption(this.text, {super.key, this.semanticLabel});

  final String text;

  /// What screen readers say instead of [text].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: CustomPaint(
          size: const Size(18, 10),
          painter: _SunriseMarkPainter(context.colors.honey, context.colors.ink),
        ),
      ),
      const SizedBox(width: Space.sm),
      Flexible(
        child: Text(
          text,
          semanticsLabel: semanticLabel,
          style: context.text.labelSmall?.copyWith(fontSize: 13).weight(FontWeight.w600),
        ),
      ),
    ],
  );
}

class _SunriseMarkPainter extends CustomPainter {
  const _SunriseMarkPainter(this.sun, this.horizon);

  final Color sun;
  final Color horizon;

  @override
  void paint(Canvas canvas, Size size) {
    final ground = size.height - 1;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width / 2, ground), radius: 7),
      pi,
      pi,
      true,
      Paint()..color = sun,
    );
    canvas.drawLine(
      Offset(0, ground),
      Offset(size.width, ground),
      Paint()
        ..color = horizon
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SunriseMarkPainter old) => old.sun != sun || old.horizon != horizon;
}

/// A short handwritten note with a honey highlighter swipe. Decoration only:
/// screen readers skip it.
class MarginNote extends StatelessWidget {
  const MarginNote(this.text, {super.key, this.angle = -0.13});

  final String text;
  final double angle;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: angle,
      child: CustomPaint(
        painter: _HighlighterPainter(context.colors.honey),
        child: Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Text(text, style: scribbleStyle(context.colors.scribble)),
        ),
      ),
    ),
  );
}

class _HighlighterPainter extends CustomPainter {
  const _HighlighterPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 5;
    canvas.drawPath(
      Path()
        ..moveTo(2, y + 1)
        ..cubicTo(size.width * 0.3, y - 2, size.width * 0.65, y - 1, size.width, y),
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_HighlighterPainter old) => old.color != color;
}

/// Cuts the top-right corner off, where [DogEar] draws it folded over.
class DogEarClipper extends CustomClipper<Path> {
  const DogEarClipper({this.fold = 24, this.radius = 18});

  final double fold;
  final double radius;

  @override
  Path getClip(Size size) {
    final r = Radius.circular(radius);
    return Path()
      ..moveTo(radius, 0)
      ..lineTo(size.width - fold, 0)
      ..lineTo(size.width, fold)
      ..lineTo(size.width, size.height - radius)
      ..arcToPoint(Offset(size.width - radius, size.height), radius: r)
      ..lineTo(radius, size.height)
      ..arcToPoint(Offset(0, size.height - radius), radius: r)
      ..lineTo(0, radius)
      ..arcToPoint(Offset(radius, 0), radius: r)
      ..close();
  }

  @override
  bool shouldReclip(DogEarClipper old) => old.fold != fold || old.radius != radius;
}

/// A sheet of paper with its top-right corner folded over.
class DogEar extends StatelessWidget {
  const DogEar({
    super.key,
    required this.child,
    required this.foldColor,
    this.borderColor,
    this.fold = 24,
    this.radius = 18,
  });

  final Widget child;
  final Color foldColor;
  final Color? borderColor;
  final double fold;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final clipper = DogEarClipper(fold: fold, radius: radius);
    return CustomPaint(
      foregroundPainter: _FoldPainter(clipper, foldColor, borderColor),
      child: ClipPath(clipper: clipper, child: child),
    );
  }
}

class _FoldPainter extends CustomPainter {
  const _FoldPainter(this.clipper, this.foldColor, this.borderColor);

  final DogEarClipper clipper;
  final Color foldColor;
  final Color? borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (borderColor case final color?) {
      canvas.drawPath(
        clipper.getClip(size),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke,
      );
    }
    final left = size.width - clipper.fold, fold = clipper.fold, corner = fold * 0.35;
    canvas.drawPath(
      Path()
        ..moveTo(left, 0)
        ..lineTo(left, fold - corner)
        ..arcToPoint(Offset(left + corner, fold), radius: Radius.circular(corner), clockwise: false)
        ..lineTo(size.width, fold)
        ..close(),
      Paint()..color = foldColor,
    );
  }

  @override
  bool shouldRepaint(_FoldPainter old) =>
      old.foldColor != foldColor || old.borderColor != borderColor || old.clipper != clipper;
}

/// The charcoal page with a honey corner and a plus: the New page symbol.
class NewPageIcon extends StatelessWidget {
  const NewPageIcon({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: size,
      child: DogEar(
        fold: size * 0.31,
        radius: size * 0.19,
        foldColor: colors.honey,
        child: ColoredBox(
          color: colors.charcoal,
          child: Padding(
            padding: EdgeInsets.only(top: size * 0.08, right: size * 0.08),
            child: Icon(Icons.add_rounded, size: size * 0.52, color: colors.onCharcoal),
          ),
        ),
      ),
    );
  }
}

/// A white circle with a thin border, for buttons at the top of a screen.
class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    icon: Icon(icon, size: 22),
    onPressed: onPressed,
    style: circleButtonStyle(context),
  );
}

ButtonStyle circleButtonStyle(BuildContext context) => IconButton.styleFrom(
  backgroundColor: context.colors.surface,
  disabledBackgroundColor: context.colors.surface,
  foregroundColor: context.colors.ink,
  side: BorderSide(color: context.colors.line),
  fixedSize: const Size.square(kTouchTarget),
);
