import 'package:flutter/rendering.dart';
import '../flip/flip_settings.dart';

class RenderTurnableBook extends RenderBox {
  RenderTurnableBook({
    required FlipSettings settings,
  }) : _settings = settings;

  FlipSettings _settings;

  FlipSettings get settings => _settings;

  set settings(FlipSettings value) {
    if (_settings == value) return;
    _settings = value;
    markNeedsLayout();
    markNeedsPaint();
  }

  @override
  void performLayout() {
    size = constraints.biggest.isFinite
        ? constraints.biggest
        : Size(_settings.width, _settings.height);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.canvas.save();
    context.canvas.translate(offset.dx, offset.dy);
    final paint = Paint()..color = _settings.pageBackgroundColor;
    context.canvas.drawRect(Offset.zero & size, paint);
    context.canvas.restore();
  }
}
