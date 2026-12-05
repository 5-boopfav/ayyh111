import '../enums/page_density.dart';
import '../enums/page_orientation.dart';
import '../model/point.dart';
import 'book_page_impl.dart';

abstract class BookPage {
  int get index;
  int? get frontCoverSideIndex => null;
  int? get backCoverSideIndex => null;

  void setDensity(PageDensity density);
  void setDrawingDensity(PageDensity density);
  void setPosition(Point pagePos);
  void setAngle(double angle);
  void setArea(List<Point> area);
  void setHardAngle(double angle);
  void setOrientation(PageOrientation orientation);
  PageDensity getDensity();
  BookPage getTemporaryCopy();

  BookPage createDetachedCopy() => getTemporaryCopy();

  static BookPage blank({
    int index = 0,
    PageDensity density = PageDensity.soft,
    PageOrientation orientation = PageOrientation.right,
  }) {
    return BookPageImpl.blank(
      index: index,
      density: density,
      orientation: orientation,
    );
  }
}
