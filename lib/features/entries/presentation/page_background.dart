import 'dart:math';
import 'dart:ui' show PointMode;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../data/entry_style.dart';
import '../data/page_palette.dart';
import 'page_design_art.dart';
import 'page_photo.dart';

/// Fills its space with a page's background. Ruled lines are drawn by
/// [RuledLinesPainter] instead, because they have to follow the text.
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({super.key, required this.style, this.scale = 1});

  final EntryStyle style;

  /// Smaller than 1 for thumbnails, so dots and squares shrink too.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final background = style.background;
    return switch (background.kind) {
      BackgroundKind.gradient => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(pageGradients[background.gradient]!.$1),
              Color(pageGradients[background.gradient]!.$2),
            ],
          ),
        ),
      ),
      BackgroundKind.design => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(background.design!.top), Color(background.design!.bottom)],
          ),
        ),
        child: CustomPaint(painter: DesignPainter(background.designId!, scale: scale)),
      ),
      BackgroundKind.photo => Stack(
        fit: StackFit.expand,
        children: [
          PagePhoto(photoId: background.photoId!),
          ColoredBox(color: Color(photoVeil(style.ink))),
        ],
      ),
      _ => ColoredBox(
        color: Color(background.baseColor),
        child: background.kind == BackgroundKind.paper
            ? CustomPaint(
                painter: PaperTexturePainter(
                  texture: background.texture!,
                  isLight: isLightColor(background.baseColor),
                  scale: scale,
                ),
              )
            : null,
      ),
    };
  }
}

Color _lineColor(bool isLightPaper) =>
    isLightPaper ? const Color(0x24503C28) : const Color(0x2EFFFFFF);

/// Dots, squares or kraft fibres. Draws nothing for lined paper.
class PaperTexturePainter extends CustomPainter {
  const PaperTexturePainter({required this.texture, required this.isLight, this.scale = 1});

  final String texture;
  final bool isLight;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = 22 * scale;
    final paint = Paint()..color = _lineColor(isLight);
    switch (texture) {
      case 'dotted':
        paint
          ..strokeWidth = 2.5 * scale
          ..strokeCap = StrokeCap.round
          ..color = paint.color.withValues(alpha: 0.28);
        canvas.drawPoints(PointMode.points, [
          for (var y = gap; y < size.height; y += gap)
            for (var x = gap; x < size.width; x += gap) Offset(x, y),
        ], paint);
      case 'grid':
        for (var y = gap; y < size.height; y += gap) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
        for (var x = gap; x < size.width; x += gap) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
      case 'kraft':
        // A fixed seed keeps the fibres still between repaints.
        final random = Random(7);
        final count = (size.width * size.height / 700 / (scale * scale)).round();
        paint.strokeWidth = scale;
        for (var i = 0; i < count; i++) {
          final start = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
          final angle = random.nextDouble() * pi;
          canvas.drawLine(start, start + Offset.fromDirection(angle, 5 * scale), paint);
        }
    }
  }

  @override
  bool shouldRepaint(PaperTexturePainter old) =>
      old.texture != texture || old.isLight != isLight || old.scale != scale;
}

/// Ruled lines just under each line of [textStyle], from the top of its child
/// down past the bottom, plus a notebook margin line.
class RuledLinesPainter extends CustomPainter {
  const RuledLinesPainter({
    required this.textStyle,
    required this.textScaler,
    required this.lineHeight,
    required this.isLight,
    required this.leftInset,
    required this.rightInset,
  });

  final TextStyle textStyle;
  final TextScaler textScaler;
  final double lineHeight;
  final bool isLight;

  /// How far the page extends beyond the text on each side.
  final double leftInset;
  final double rightInset;

  @override
  void paint(Canvas canvas, Size size) {
    // Measured while painting because bundled fonts can finish loading late.
    final sample = TextPainter(
      text: TextSpan(text: 'x', style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final baseline = sample.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    sample.dispose();

    final paint = Paint()..color = _lineColor(isLight);
    // Carry on to the bottom of the screen; the scroll view clips the rest.
    final bottom = size.height + 2000;
    for (var y = baseline + 4; y < bottom; y += lineHeight) {
      canvas.drawLine(Offset(-leftInset, y), Offset(size.width + rightInset, y), paint);
    }
    final marginX = 14 - leftInset;
    canvas.drawLine(
      Offset(marginX, 0),
      Offset(marginX, bottom),
      Paint()
        ..color = const Color(0x40C2513C)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(RuledLinesPainter old) =>
      old.textStyle != textStyle ||
      old.textScaler != textScaler ||
      old.lineHeight != lineHeight ||
      old.isLight != isLight;
}

/// Rounds its child's height up to a whole number of lines, so whatever comes
/// next is back on the ruled lines.
class SnapToLines extends SingleChildRenderObjectWidget {
  const SnapToLines({super.key, required this.lineHeight, required super.child});

  final double lineHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSnapToLines(lineHeight);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) =>
      (renderObject as _RenderSnapToLines).lineHeight = lineHeight;
}

class _RenderSnapToLines extends RenderProxyBox {
  _RenderSnapToLines(this._lineHeight);

  double _lineHeight;
  set lineHeight(double value) {
    if (value == _lineHeight) return;
    _lineHeight = value;
    markNeedsLayout();
  }

  Size _snap(Size child, BoxConstraints constraints) => constraints.constrain(
    // The small allowance stops rounding errors from adding a whole line.
    Size(child.width, ((child.height - 0.5) / _lineHeight).ceil() * _lineHeight),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _snap(child!.getDryLayout(constraints), constraints);

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = _snap(child!.size, constraints);
  }
}
