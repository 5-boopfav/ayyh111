// lib/mushaf_flip/src/widgets/page_edges.dart
import 'package:flutter/painting.dart';

class PageEdges {
  static double extent({required bool enabled, required double maxWidth}) {
    if (!enabled || maxWidth <= 0) return 0;
    return maxWidth;
  }

  static void paint(
    Canvas canvas, {
    required double leftEdge,
    required double rightEdge,
    required double top,
    required double height,
    required double read,
    required bool showRead,
    required double maxWidth,
    required Color paperColor,
  }) {
    if (maxWidth <= 0 || height <= 0) return;
    final p = Paint()
      ..color = Color.lerp(paperColor, const Color(0xFF000000), 0.14)!
      ..style = PaintingStyle.fill;

    if (showRead && read > 0) {
      final w = maxWidth * read.clamp(0.0, 1.0);
      canvas.drawRect(Rect.fromLTWH(leftEdge - w, top, w, height), p);
    }
    final remaining = (1.0 - read).clamp(0.0, 1.0);
    if (remaining > 0) {
      final w = maxWidth * remaining;
      canvas.drawRect(Rect.fromLTWH(rightEdge, top, w, height), p);
    }
  }
}
