import '../enums/page_density.dart';
import '../enums/page_orientation.dart';
import '../model/point.dart';

abstract class BookPage {
  void setDensity(PageDensity density);
  void setDrawingDensity(PageDensity density);
  void setPosition(Point pagePos);
  void setAngle(double angle);
  void setArea(List<Point> area);
  void setHardAngle(double angle);
  void setOrientation(PageOrientation orientation);
  PageDensity getDensity();
  BookPage getTemporaryCopy();
}
