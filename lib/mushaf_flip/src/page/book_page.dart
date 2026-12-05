import '../enums/turnable_enums.dart';
import '../model/turnable_models.dart';
import 'book_page_impl.dart';

abstract class BookPage {
  int get index;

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

  static BookPage blank([int index = 0]) {
    return BookPageImpl.blank(index);
  }
}
