import '../enums/turnable_enums.dart';
import '../model/point.dart';
import '../page/page_flip.dart';
import '../render/render_page.dart';

class FlipProcess {
  FlipProcess(this.app, this.render);

  PageFlip app;
  RenderPage render;
  FlipDirection? direction;

  void updateApp(PageFlip newApp, RenderPage newRender) {
    app = newApp;
    render = newRender;
  }

  bool checkDirection(FlipDirection dir) {
    final col = app.getPageCollection();
    if (col == null) return false;
    if (dir == FlipDirection.forward) {
      return col.getCurrentPageIndex() < app.getPageCount() - 1;
    } else {
      return col.getCurrentPageIndex() > 0;
    }
  }

  bool isPointOnCorners(Point globalPos) => false;

  void hoverCorner(Point globalPos, {double zone = 40.0}) {}

  void releaseCorner() {}

  void abortFlip() {
    app.updateState(FlippingState.read);
  }

  void start(Point pos) {
    app.updateState(FlippingState.userFold);
  }

  void fold(Point pos) {}

  void stopMove() {
    app.updateState(FlippingState.read);
  }

  void flipNext([FlipCorner corner = FlipCorner.top]) {
    app.turnToNextPage();
  }

  void flipPrev([FlipCorner corner = FlipCorner.top]) {
    app.turnToPrevPage();
  }

  void flipToPage(int pageIndex, [FlipCorner corner = FlipCorner.top]) {
    app.turnToPage(pageIndex);
  }

  void showCorner(Point pos, {double cornerSize = 36.0}) {
    app.updateState(FlippingState.foldCorner);
  }
}
