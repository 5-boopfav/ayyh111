import 'dart:ui';
import '../enums/flip_direction.dart';

class Point {
  final double x;
  final double y;

  const Point(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Point &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => Object.hash(x, y);
}

class Segment {
  final Point a;
  final Point b;

  const Segment(this.a, this.b);
}

class RectPoints {
  final Point topLeft;
  final Point topRight;
  final Point bottomLeft;
  final Point bottomRight;

  const RectPoints({
    required this.topLeft,
    required this.topRight,
    required this.bottomLeft,
    required this.bottomRight,
  });
}

class PageRect {
  final double left;
  final double top;
  final double width;
  final double height;
  final double pageWidth;

  const PageRect({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.pageWidth,
  });
}

class PageState {
  Point position = const Point(0, 0);
  double angle = 0;
  double hardAngle = 0;
  double hardDrawingAngle = 0;
  List<Point> area = const <Point>[];
}

class Shadow {
  final Point pos;
  final double angle;
  final double width;
  final double opacity;
  final FlipDirection direction;
  final double progress;

  const Shadow({
    required this.pos,
    required this.angle,
    required this.width,
    required this.opacity,
    required this.direction,
    required this.progress,
  });
}
