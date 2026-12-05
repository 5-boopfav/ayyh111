import 'package:flutter/widgets.dart';
import '../enums/turnable_enums.dart';
import '../model/turnable_models.dart';
import 'book_page.dart';

class BookPageImpl extends BookPage {
  BookPageImpl({
    required this.index,
    this.child,
    PageDensity density = PageDensity.soft,
    PageOrientation orientation = PageOrientation.right,
  })  : _density = density,
        _drawingDensity = density,
        _orientation = orientation;

  static int frontCoverSideIndex = 0;
  static int backCoverSideIndex = 0;

  @override
  final int index;

  final Widget? child;

  PageDensity _density;
  PageDensity _drawingDensity;
  PageOrientation _orientation;
  Point _position = const Point(0, 0);
  double _angle = 0;
  double _hardAngle = 0;
  List<Point> _area = const <Point>[];

  static BookPageImpl blank([int index = 0]) {
    return BookPageImpl(
      index: index,
      child: const SizedBox.shrink(),
    );
  }

  @override
  BookPageImpl createDetachedCopy() {
    return BookPageImpl(
      index: index,
      child: child,
      density: _density,
      orientation: _orientation,
    )
      .._drawingDensity = _drawingDensity
      .._position = _position
      .._angle = _angle
      .._hardAngle = _hardAngle
      .._area = List<Point>.from(_area);
  }

  @override
  void setDensity(PageDensity density) {
    _density = density;
  }

  @override
  void setDrawingDensity(PageDensity density) {
    _drawingDensity = density;
  }

  @override
  void setPosition(Point pagePos) {
    _position = pagePos;
  }

  @override
  void setAngle(double angle) {
    _angle = angle;
  }

  @override
  void setArea(List<Point> area) {
    _area = area;
  }

  @override
  void setHardAngle(double angle) {
    _hardAngle = angle;
  }

  @override
  void setOrientation(PageOrientation orientation) {
    _orientation = orientation;
  }

  @override
  PageDensity getDensity() => _drawingDensity;

  @override
  BookPage getTemporaryCopy() => createDetachedCopy();
}
