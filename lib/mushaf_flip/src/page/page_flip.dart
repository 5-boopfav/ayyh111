import 'dart:async';
import '../collection/page_collection_impl.dart';
import '../enums/flip_corner.dart';
import '../enums/flip_direction.dart';
import '../enums/flipping_state.dart';
import '../enums/page_flip_event.dart';
import '../event/event_object.dart';
import '../flip/flip_process.dart';
import '../flip/flip_settings.dart';
import '../model/page_rect.dart';
import '../model/point.dart';
import '../model/rect_points.dart';
import '../render/render_page.dart';

class PageFlip {
  FlipSettings _settings;
  RenderPage? render;
  PageCollectionImpl? pages;
  late FlipProcess flipProcess;

  final Map<PageFlipEvent, List<EventCallback>> _listeners = {};
  FlippingState? _currentState;
  Timer? _peekTimer;

  PageFlip(this._settings) {
    flipProcess = FlipProcess(this, _PlaceholderRenderPage(_settings));
  }

  RenderPage? get renderNullable =>
      render is _PlaceholderRenderPage ? null : render;

  FlipSettings get getSettings => _settings;

  set renderPage(RenderPage value) {
    render = value;
    flipProcess.updateApp(this, value);
  }

  PageCollectionImpl? getPageCollection() => pages;

  void updateSetting(FlipSettings newSettings) {
    _settings = newSettings;
    if (render != null) {
      flipProcess.updateApp(this, render!);
    }
  }

  void on(PageFlipEvent event, EventCallback callback) {
    _listeners.putIfAbsent(event, () => <EventCallback>[]).add(callback);
  }

  void off(PageFlipEvent event, [EventCallback? callback]) {
    if (callback == null) {
      _listeners.remove(event);
    } else {
      _listeners[event]?.remove(callback);
    }
  }

  void trigger(PageFlipEvent event, Object? sender, dynamic data) {
    final list = _listeners[event];
    if (list == null) return;
    final evt = WidgetEvent(type: event, sender: sender, data: data);
    for (final cb in List<EventCallback>.from(list)) {
      cb(evt);
    }
  }

  void updateState(FlippingState state) {
    _currentState = state;
    trigger(PageFlipEvent.changeState, this, state);
  }

  FlippingState? getState() => _currentState;

  int getCurrentPageIndex() => pages?.getCurrentPageIndex() ?? 0;

  int getPageCount() => pages?.pageCount ?? 0;

  bool canFlipNext() => flipProcess.checkDirection(FlipDirection.forward);

  bool canFlipPrev() => flipProcess.checkDirection(FlipDirection.back);

  bool isPointOnCorners(Point globalPos) =>
      flipProcess.isPointOnCorners(globalPos);

  void hoverCorner(Point globalPos) {
    final r = render;
    if (r == null) return;
    flipProcess.hoverCorner(
      globalPos,
      zone: _settings.cornerHoverSize,
    );
  }

  void releaseCorner() {
    flipProcess.releaseCorner();
  }

  void abortFlip() {
    flipProcess.abortFlip();
  }

  void startUserTouch(Point pos, [double? timeMs]) {
    flipProcess.start(pos);
  }

  void userMove(Point pos, bool isUser, [double? timeMs]) {
    flipProcess.fold(pos);
  }

  void userStop(Point pos, bool isCancel, [double? timeMs]) {
    if (isCancel) {
      flipProcess.abortFlip();
    } else {
      flipProcess.stopMove();
    }
  }

  void flipNext([FlipCorner corner = FlipCorner.top]) {
    flipProcess.flipNext(corner);
    if (render != null) {
      try {
        (render as dynamic).ensureAnimating();
      } catch (_) {}
    }
  }

  void flipPrev([FlipCorner corner = FlipCorner.top]) {
    flipProcess.flipPrev(corner);
    if (render != null) {
      try {
        (render as dynamic).ensureAnimating();
      } catch (_) {}
    }
  }

  void flip(int pageIndex, [FlipCorner corner = FlipCorner.top]) {
    flipProcess.flipToPage(pageIndex, corner);
    if (render != null) {
      try {
        (render as dynamic).ensureAnimating();
      } catch (_) {}
    }
  }

  void turnToPage(int pageIndex) {
    final col = pages;
    if (col == null || render == null) return;
    col.show(pageIndex);
    trigger(PageFlipEvent.flip, this, col.getCurrentPageIndex());
  }

  void turnToNextPage() {
    final col = pages;
    if (col == null) return;
    final nextSpread = col.getCurrentSpreadIndex() + 1;
    if (nextSpread < col.getSpread().length) {
      col.setCurrentSpreadIndex(nextSpread);
      col.show(col.getCurrentPageIndex());
      trigger(PageFlipEvent.flip, this, col.getCurrentPageIndex());
    }
  }

  void turnToPrevPage() {
    final col = pages;
    if (col == null) return;
    final prevSpread = col.getCurrentSpreadIndex() - 1;
    if (prevSpread >= 0) {
      col.setCurrentSpreadIndex(prevSpread);
      col.show(col.getCurrentPageIndex());
      trigger(PageFlipEvent.flip, this, col.getCurrentPageIndex());
    }
  }

  bool peek() {
    if (_currentState != null && _currentState != FlippingState.read) {
      return false;
    }
    if (!canFlipNext() || render == null) return false;
    final rect = render!.getRect();
    final pt = Point(rect.left + rect.pageWidth * 2 - 20, 20);
    flipProcess.showCorner(pt, cornerSize: 36);
    if (render != null) {
      try {
        (render as dynamic).ensureAnimating();
      } catch (_) {}
    }
    _peekTimer?.cancel();
    _peekTimer = Timer(const Duration(milliseconds: 500), () {
      flipProcess.releaseCorner();
      if (render != null) {
        try {
          (render as dynamic).ensureAnimating();
        } catch (_) {}
      }
    });
    return true;
  }

  void cancelPeek() {
    _peekTimer?.cancel();
    _peekTimer = null;
  }
}

class _PlaceholderRenderPage implements RenderPage {
  final FlipSettings _s;
  _PlaceholderRenderPage(this._s);

  @override
  void render(double timer) {}
  @override
  void startAnimation(List frames, double duration, onAnimateEnd) {}
  @override
  void finishAnimation() {}
  @override
  dynamic calculateBoundsRect() => null;
  @override
  void setShadowData(pos, angle, progress, direction) {}
  @override
  void clearShadow() {}
  @override
  double getBlockWidth() => _s.width;
  @override
  double getBlockHeight() => _s.height;
  @override
  dynamic getDirection() => null;
  @override
  PageRect getRect() => throw StateError('RenderPage not attached');
  @override
  FlipSettings getSettings() => _s;
  @override
  dynamic getOrientation() => null;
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
  void updateApp(PageFlip app) {}
}
