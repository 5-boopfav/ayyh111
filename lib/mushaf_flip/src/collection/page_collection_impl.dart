import '../enums/book_orientation.dart';
import '../enums/flip_direction.dart';
import '../page/book_page.dart';
import '../page/book_page_impl.dart';
import '../page/page_flip.dart';
import '../render/render_page.dart';

class PageCollectionImpl {
  final PageFlip app;
  final RenderPage render;
  int pageCount;

  final List<BookPageImpl> _pages = <BookPageImpl>[];
  final List<List<int>> _spreads = <List<int>>[];
  int _currentSpreadIndex = 0;

  PageCollectionImpl(this.app, this.render, this.pageCount);

  void loadBookPages() {
    _pages.clear();
    for (int i = 0; i < pageCount; i++) {
      _pages.add(BookPageImpl(index: i));
    }
    _rebuildSpreads();
  }

  void _rebuildSpreads() {
    _spreads.clear();
    if (pageCount <= 0) return;

    final isSingle = render.getOrientation() == BookOrientation.portrait;
    if (isSingle) {
      for (int i = 0; i < pageCount; i++) {
        _spreads.add(<int>[i]);
      }
    } else {
      if (app.getSettings.showCover) {
        _spreads.add(<int>[BookPageImpl.frontCoverSideIndex, 0]);
        for (int i = 1; i < pageCount; i += 2) {
          if (i + 1 < pageCount) {
            _spreads.add(<int>[i, i + 1]);
          } else {
            _spreads.add(<int>[i, BookPageImpl.backCoverSideIndex]);
          }
        }
      } else {
        for (int i = 0; i < pageCount; i += 2) {
          if (i + 1 < pageCount) {
            _spreads.add(<int>[i, i + 1]);
          } else {
            _spreads.add(<int>[i]);
          }
        }
      }
    }
    _currentSpreadIndex = _currentSpreadIndex.clamp(0, _spreads.length - 1);
  }

  List<List<int>> getSpread() => _spreads;

  int getCurrentSpreadIndex() => _currentSpreadIndex;

  void setCurrentSpreadIndex(int index) {
    if (_spreads.isEmpty) return;
    _currentSpreadIndex = index.clamp(0, _spreads.length - 1);
  }

  int getSpreadIndexByPage(int pageIndex) {
    for (int i = 0; i < _spreads.length; i++) {
      if (_spreads[i].contains(pageIndex)) return i;
    }
    return 0;
  }

  int getCurrentPageIndex() {
    if (_spreads.isEmpty) return 0;
    final spread = _spreads[_currentSpreadIndex];
    for (final idx in spread) {
      if (idx >= 0 && idx < pageCount) return idx;
    }
    return 0;
  }

  BookPage? _pageFromIndex(int index) {
    if (index < 0) return BookPageImpl.blank(index);
    if (index >= _pages.length) return null;
    return _pages[index].createDetachedCopy();
  }

  BookPage? getFlippingPage(FlipDirection direction) {
    final currentIdx = getCurrentPageIndex();
    if (direction == FlipDirection.forward) {
      return _pageFromIndex(currentIdx);
    } else {
      final prevIdx = currentIdx - 1;
      return prevIdx >= 0 ? _pageFromIndex(prevIdx) : null;
    }
  }

  BookPage? getBottomPage(FlipDirection direction) {
    final currentIdx = getCurrentPageIndex();
    if (direction == FlipDirection.forward) {
      final nextIdx = currentIdx + 1;
      return nextIdx < pageCount ? _pageFromIndex(nextIdx) : null;
    } else {
      final prevIdx = currentIdx - 1;
      return prevIdx >= 0 ? _pageFromIndex(prevIdx) : null;
    }
  }

  BookPage? nextBy(BookPage page) {
    if (page is! BookPageImpl) return null;
    final nextIdx = page.index + 1;
    return nextIdx < pageCount ? _pageFromIndex(nextIdx) : null;
  }

  BookPage? prevBy(BookPage page) {
    if (page is! BookPageImpl) return null;
    final prevIdx = page.index - 1;
    return prevIdx >= 0 ? _pageFromIndex(prevIdx) : null;
  }

  void show(int pageIndex) {
    _rebuildSpreads();
    if (_spreads.isEmpty) return;
    _currentSpreadIndex = getSpreadIndexByPage(
      pageIndex.clamp(0, pageCount - 1),
    );
    final spread = _spreads[_currentSpreadIndex];
    final isSingle = render.getOrientation() == BookOrientation.portrait;
    if (isSingle) {
      render.setLeftPage(null);
      render.setRightPage(_pageFromIndex(spread.first));
    } else {
      final leftIdx = spread.isNotEmpty ? spread[0] : -1;
      final rightIdx = spread.length > 1 ? spread[1] : -1;
      render.setLeftPage(leftIdx >= 0 ? _pageFromIndex(leftIdx) : null);
      render.setRightPage(rightIdx >= 0 ? _pageFromIndex(rightIdx) : null);
    }
  }
}
