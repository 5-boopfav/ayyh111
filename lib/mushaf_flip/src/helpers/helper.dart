import 'dart:math' as math;
import 'dart:ui';
import '../model/point.dart';
import '../model/segment.dart';

class Helper {
  static double getDistanceBetweenTwoPoint(Point a, Point b) {
    return math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
  }

  static bool isDegenerateArea(List<Point> points) {
    if (points.length < 3) return true;
    double area2 = 0;
    for (int i = 0; i < points.length; i++) {
      final p1 = points[i];
      final p2 = points[(i + 1) % points.length];
      area2 += (p1.x * p2.y) - (p2.x * p1.y);
    }
    return area2.abs() < 1.0;
  }

  static Point limitPointToCircle(Point center, double radius, Point target) {
    final dx = target.x - center.x;
    final dy = target.y - center.y;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist <= radius || dist == 0) return target;
    final scale = radius / dist;
    return Point(center.x + dx * scale, center.y + dy * scale);
  }

  static double getAngleBetweenTwoLine(Segment s1, Segment s2) {
    final dx1 = s1.b.x - s1.a.x;
    final dy1 = s1.b.y - s1.a.y;
    final dx2 = s2.b.x - s2.a.x;
    final dy2 = s2.b.y - s2.a.y;
    final a1 = math.atan2(dy1, dx1);
    final a2 = math.atan2(dy2, dx2);
    return a1 - a2;
  }

  static Point? getIntersectBetweenTwoSegment(
    Rect bounds,
    Segment seg1,
    Segment seg2,
  ) {
    final x1 = seg1.a.x;
    final y1 = seg1.a.y;
    final x2 = seg1.b.x;
    final y2 = seg1.b.y;

    final x3 = seg2.a.x;
    final y3 = seg2.a.y;
    final x4 = seg2.b.x;
    final y4 = seg2.b.y;

    final denom = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4);
    if (denom.abs() < 1e-6) return null;

    final t = ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / denom;
    final u = -((x1 - x2) * (y1 - y3) - (y1 - y2) * (x1 - x3)) / denom;

    if (t >= 0 && t <= 1 && u >= 0 && u <= 1) {
      final px = x1 + t * (x2 - x1);
      final py = y1 + t * (y2 - y1);
      if (px >= bounds.left &&
          px <= bounds.right &&
          py >= bounds.top &&
          py <= bounds.bottom) {
        return Point(px, py);
      }
    }
    return null;
  }
}
