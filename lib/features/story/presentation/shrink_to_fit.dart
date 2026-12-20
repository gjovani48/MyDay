import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Fits a page of any length into the space available. Longer pages are laid
/// out wider and drawn smaller, so the text still fills the width. A page too
/// long even at [minScale] fades out at the bottom.
class ShrinkToFit extends StatelessWidget {
  const ShrinkToFit({super.key, required this.child, this.minScale = 0.5});

  final Widget child;
  final double minScale;

  /// The part at the bottom that fades. Pages that fit never reach it.
  static const _fade = 0.06;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.black, Colors.black, Colors.transparent],
      stops: [0, 1 - _fade, 1],
    ).createShader(bounds),
    child: ClipRect(
      child: _ShrinkToFit(minScale: minScale, usable: 1 - _fade, child: child),
    ),
  );
}

class _ShrinkToFit extends SingleChildRenderObjectWidget {
  const _ShrinkToFit({required this.minScale, required this.usable, required super.child});

  final double minScale;
  final double usable;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderShrinkToFit(minScale, usable);
}

class _RenderShrinkToFit extends RenderProxyBox {
  _RenderShrinkToFit(this._minScale, this._usable);

  final double _minScale;
  final double _usable;
  double _scale = 1;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    for (_scale = 1; ; _scale -= 0.05) {
      child!.layout(BoxConstraints.tightFor(width: size.width / _scale), parentUsesSize: true);
      if (child!.size.height * _scale <= size.height * _usable) break;
      if (_scale - 0.05 < _minScale) break;
    }
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => false;
}
