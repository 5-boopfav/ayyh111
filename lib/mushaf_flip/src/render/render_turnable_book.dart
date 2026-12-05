import 'package:flutter/rendering.dart';
import '../collection/page_collection_impl.dart';
import '../enums/book_orientation.dart';
import '../enums/flip_direction.dart';
import '../flip/flip_settings.dart';
import '../model/page_rect.dart';
import '../model/point.dart';
import '../model/rect_points.dart';
import '../page/page_flip.dart';
import '../render/render_page.dart';

class RenderTurnableBook extends RenderBox implements RenderPage {
  RenderTurnableBook(
    this._pageFlip,
    this._settings,
  );

  PageFlip _pageFlip;
  FlipSettings _settings;

  int coverSideCount = 0;
  bool isZoomed = false;
  PageCollectionImpl? collection;

  FlipSettings get settings => _settings;

  void updateSettings(FlipSettings newSettings) {
    _settings = newSettings;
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

  @override
  void render(double timer) {
    markNeedsPaint();
  }

  @override
  void startAnimation(List frames, double duration, onAnimateEnd) {
    markNeedsPaint();
  }

  @override
  void finishAnimation() {
    markNeedsPaint();
  }

  @override
  dynamic calculateBoundsRect() => PageRect(
        left: 0,
        top: 0,
        right: size.width,
        bottom: size.height,
        pageWidth: size.width,
        pageHeight: size.height,
      );

  @override
  void setShadowData(pos, angle, progress, direction) {}

  @override
  void clearShadow() {}

  @override
  double getBlockWidth() => size.width > 0 ? size.width : _settings.width;

  @override
  double getBlockHeight() => size.height > 0 ? size.height : _settings.height;

  @override
  FlipDirection? getDirection() => null;

  @override
  PageRect getRect() => PageRect(
        left: 0,
        top: 0,
        right: size.width,
        bottom: size.height,
        pageWidth: size.width,
        pageHeight: size.height,
      );

  @override
  FlipSettings getSettings() => _settings;

  @override
  BookOrientation? getOrientation() => null;

  @override
  void setPageRect(pageRect) {}

  @override
  void setDirection(direction) {}

  @override
  void setRightPage(page) {}

  @override
  void setLeftPage(page) {}

  @override
  void setBottomPage(page) {}

  @override
  void setFlippingPage(page) {}

  @override
  Point convertToBook(Point pos) => pos;

  @override
  Point convertToPage(Point pos, [direction]) => pos;

  @override
  Point? convertToGlobal(Point? pos, [direction]) => pos;

  @override
  RectPoints convertRectToGlobal(RectPoints rect, [direction]) => rect;

  @override
  void updateApp(PageFlip app) {
    _pageFlip = app;
  }
}
