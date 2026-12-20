import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

enum SunriseDay { written, today, open }

/// The week as a 7-part arc around a rising sun. Written days are honey,
/// today is charcoal until it's written, the rest are grey.
class SunriseArc extends StatelessWidget {
  const SunriseArc({super.key, required this.days});

  final List<SunriseDay> days;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(148, 84), painter: _SunrisePainter(days, context.colors));
}

class _SunrisePainter extends CustomPainter {
  const _SunrisePainter(this.days, this.colors);

  final List<SunriseDay> days;
  final MyDayColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radius = size.width / 2 - 8;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    final step = pi / days.length;
    const gap = 0.2;
    for (final (i, day) in days.indexed) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        pi + step * i + gap / 2,
        step - gap,
        false,
        pen
          ..color = switch (day) {
            SunriseDay.written => colors.honey,
            SunriseDay.today => colors.charcoal,
            SunriseDay.open => colors.track,
          },
      );
    }
    for (final (r, alpha) in [(28.0, 0.4), (18.5, 1.0)]) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        pi,
        pi,
        true,
        Paint()..color = colors.honey.withValues(alpha: alpha),
      );
    }
    canvas.drawLine(
      center - const Offset(41, 0),
      center + const Offset(41, 0),
      pen
        ..color = colors.charcoal
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(_SunrisePainter old) => old.days != days || old.colors != colors;
}

/// A small half sun, for the selected day and the MyDay tag.
class HalfSun extends StatelessWidget {
  const HalfSun({super.key, this.width = 22});

  final double width;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: width / 2,
    decoration: BoxDecoration(
      color: context.colors.honey,
      borderRadius: BorderRadius.vertical(top: Radius.circular(width)),
    ),
  );
}

/// MyDay's logo: a sun rising out of an open book.
class MyDayLogo extends StatelessWidget {
  const MyDayLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 100, 100), const Radius.circular(22)),
      Paint()..color = logoCharcoal,
    );
    paintLogoMark(canvas);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}

/// The logo's own colour, the same in both themes.
const logoCharcoal = Color(0xFF243029);

/// The sun and book on a 100 x 100 grid, without the tile behind them. Also
/// used to make the app icon.
void paintLogoMark(Canvas canvas) {
  const sun = Color(0xFFF2C14E);
  const center = Offset(50, 56);
  canvas.drawCircle(center, 15, Paint()..color = sun);
  final ray = Paint()
    ..color = sun
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  for (var i = 1; i <= 5; i++) {
    final angle = -pi * i / 6;
    canvas.drawLine(
      center + Offset.fromDirection(angle, 20),
      center + Offset.fromDirection(angle, 27),
      ray,
    );
  }
  void page(double Function(double x) at, Color color) => canvas.drawPath(
    Path()
      ..moveTo(at(14), 60)
      ..cubicTo(at(26), 54, at(40), 56, 50, 62)
      ..lineTo(50, 82)
      ..cubicTo(at(40), 76, at(26), 74, at(14), 80)
      ..close(),
    Paint()..color = color,
  );
  page((x) => x, const Color(0xFFFBF7F1));
  page((x) => 100 - x, const Color(0xFFF1E4D0));
  canvas.drawLine(
    const Offset(50, 62),
    const Offset(50, 82),
    Paint()
      ..color = logoCharcoal
      ..strokeWidth = 1.6,
  );
}
