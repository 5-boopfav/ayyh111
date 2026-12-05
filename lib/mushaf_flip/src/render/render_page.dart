import 'package:flutter/rendering.dart';
import '../enums/book_orientation.dart';
import '../enums/flip_direction.dart';
import '../flip/flip_settings.dart';
import '../model/page_rect.dart';
import '../model/point.dart' as model;
import '../model/rect_points.dart';
import '../page/book_page.dart';
import '../page/page_flip.dart';

typedef FrameAction = void Function();
typedef AnimationSuccessAction = void Function();

abstract class RenderPage {
  void render(double timer);
  void startAnimation(
    List<FrameAction> frames,
    double duration,
    AnimationSuccessAction onAnimateEnd,
  );
  void finishAnimation();
  BookOrientation calculateBoundsRect();
  void setShadowData(
    model.Point pos,
    double angle,
    double progress,
    FlipDirection direction,
  );
  void clearShadow();
  double getBlockWidth();
  double getBlockHeight();
  FlipDirection? getDirection();
  PageRect getRect();
  FlipSettings getSettings();
  BookOrientation? getOrientation();
  void setPageRect(RectPoints pageRect);
  void setDirection(FlipDirection direction);
  void setRightPage(BookPage? page);
  void setLeftPage(BookPage? page);
  void setBottomPage(BookPage? page);
  void setFlippingPage(BookPage? page);
  model.Point convertToBook(model.Point pos);
  model.Point convertToPage(model.Point pos, [FlipDirection? direction]);
  model.Point? convertToGlobal(model.Point? pos, [FlipDirection? direction]);
  RectPoints convertRectToGlobal(RectPoints rect, [FlipDirection? direction]);
  void updateApp(PageFlip app);
}
