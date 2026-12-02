import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turnable_page/turnable_page.dart';

import '../data/app_data.dart';
import '../main.dart';
import '../models/page_theme_palette.dart';
import '../widgets/mushaf_sheet.dart';

class KhatmaMushafTab extends StatefulWidget {
  final bool soundEnabled;
  final bool vibrationEnabled;
  final void Function(
    int page,
    int readToday,
    int goal,
    bool controlsVisible,
  )? onProgressChanged;

  const KhatmaMushafTab({
    super.key,
    required this.soundEnabled,
    required this.vibrationEnabled,
    this.onProgressChanged,
  });

  @override
  State<KhatmaMushafTab> createState() => _KhatmaMushafTabState();
}

class _KhatmaMushafTabState extends State<KhatmaMushafTab> {
  static const int totalPages = 604;

  static const Color _softBookmarkRed = Color(0xFFC94A4A);
  static const Color _softBookmarkRedLight = Color(0xFFD96B6B);
  static const Color _softBookmarkRedDark = Color(0xFF9E3434);

  late PageFlipController _flipController;
  int _lastSyncedPageIndex = 0;
  int _turnableResetCounter = 0;
  bool _isProgrammaticJump = false;

  int _currentPage = 1;
  int? _bookmarkedPage;
  int? _secondaryBookmarkPage;
  double _ribbonDropRatio = 0.34;
  int _dailyWirdGoalPages = 20;
  int _wirdReadToday = 0;
  String _lastWirdDate = '';
  double _pageScale = 1.0;

  String _selectedThemeId = 'mushaf_blue';
  double _themeHue = 196.0;
  double _themeShade = 0.08;
  bool _showBottomBar = false;

  Offset? _pointerDownPos;
  Offset? _pointerCurrentPos;
  bool _movedDuringTouch = false;
  bool _isPortraitDragging = false;

  @override
  void initState() {
    super.initState();
    _flipController = PageFlipController();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final savedDate = prefs.getString('last_wird_date') ?? today;
    final savedWird =
        savedDate == today ? (prefs.getInt('wird_read_today') ?? 0) : 0;

    if (!mounted) return;
    final int loadedPage =
        (prefs.getInt('current_page') ?? 1).clamp(1, totalPages);
    setState(() {
      _currentPage = loadedPage;
      _bookmarkedPage = prefs.getInt('bookmarked_page');
      _secondaryBookmarkPage = prefs.getInt('secondary_bookmark_page');
      _ribbonDropRatio =
          (prefs.getDouble('ribbon_drop_ratio') ?? 0.34).clamp(0.14, 0.78);
      _pageScale = (prefs.getDouble('page_scale') ?? 1.0).clamp(0.9, 1.25);
      _dailyWirdGoalPages = prefs.getInt('daily_wird_goal') ?? 20;
      _selectedThemeId = prefs.getString('theme_preset_id') ?? 'mushaf_blue';
      _themeHue = (prefs.getDouble('theme_hue') ?? 196.0).clamp(0.0, 360.0);
      _themeShade = (prefs.getDouble('theme_shade') ?? 0.08).clamp(0.0, 1.0);
      _showBottomBar = prefs.getBool('show_bottom_bar') ?? false;
      _lastWirdDate = today;
      _wirdReadToday = savedWird;
      _lastSyncedPageIndex = (loadedPage - 1).clamp(0, totalPages - 1);
    });
    _notifyParent();
    _syncTurnableToPage(loadedPage, animate: false);
  }

  void _syncTurnableToPage(int page, {required bool animate}) {
    final int targetIndex = (page - 1).clamp(0, totalPages - 1);
    final int previousIndex = _lastSyncedPageIndex;
    if (targetIndex == previousIndex && _turnableResetCounter > 0) return;

    final int delta = targetIndex - previousIndex;
    _lastSyncedPageIndex = targetIndex;

    if (animate && delta == 1) {
      _isProgrammaticJump = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _flipController.nextPage();
        } catch (_) {
          // يتجنب أي استدعاء مبكر قبل ارتباط المتحكم بالواجهة
        } finally {
          _isProgrammaticJump = false;
        }
      });
      return;
    }

    if (animate && delta == -1) {
      _isProgrammaticJump = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _flipController.previousPage();
        } catch (_) {
          // يتجنب أي استدعاء مبكر قبل ارتباط المتحكم بالواجهة
        } finally {
          _isProgrammaticJump = false;
        }
      });
      return;
    }

    setState(() {
      _flipController = PageFlipController();
      _turnableResetCounter++;
    });
  }

  void _notifyParent() {
    widget.onProgressChanged?.call(
      _currentPage,
      _wirdReadToday,
      _dailyWirdGoalPages,
      _showBottomBar,
    );
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('current_page', _currentPage);
    if (_bookmarkedPage != null) {
      await prefs.setInt('bookmarked_page', _bookmarkedPage!);
    } else {
      await prefs.remove('bookmarked_page');
    }
    if (_secondaryBookmarkPage != null) {
      await prefs.setInt('secondary_bookmark_page', _secondaryBookmarkPage!);
    } else {
      await prefs.remove('secondary_bookmark_page');
    }
    await prefs.setDouble('ribbon_drop_ratio', _ribbonDropRatio);
    await prefs.setDouble('page_scale', _pageScale);
    await prefs.setInt('daily_wird_goal', _dailyWirdGoalPages);
    await prefs.setString('theme_preset_id', _selectedThemeId);
    await prefs.setDouble('theme_hue', _themeHue);
    await prefs.setDouble('theme_shade', _themeShade);
    await prefs.setBool('show_bottom_bar', _showBottomBar);
    await prefs.setString('last_wird_date', _lastWirdDate);
    await prefs.setInt('wird_read_today', _wirdReadToday);
    _notifyParent();
  }

  void _advanceWirdOnce() {
    final today = _todayKey();
    if (_lastWirdDate != today) {
      _lastWirdDate = today;
      _wirdReadToday = 0;
    }
    if (_wirdReadToday < _dailyWirdGoalPages) {
      _wirdReadToday++;
    }
  }

  void _handleTurnablePageChanged(int leftIndex, int rightIndex) {
    if (_isProgrammaticJump) return;
    final int activeIndex = rightIndex >= 0
        ? rightIndex
        : (leftIndex >= 0 ? leftIndex : _lastSyncedPageIndex);
    _lastSyncedPageIndex = activeIndex.clamp(0, totalPages - 1);
    final int newPage = (_lastSyncedPageIndex + 1).clamp(1, totalPages);
    if (newPage == _currentPage) return;

    final bool movedForward = newPage > _currentPage;
    setState(() {
      if (movedForward) {
        _advanceWirdOnce();
      }
      _currentPage = newPage;
      _isPortraitDragging = false;
      _pointerDownPos = null;
      _pointerCurrentPos = null;
    });
    _saveState();
    SubtleAudioEffects.playPageTurn(enabled: widget.soundEnabled);
    if (widget.vibrationEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void _jumpToPage(int page, {bool animate = false}) {
    final int clamped = page.clamp(1, totalPages);
    setState(() => _currentPage = clamped);
    _saveState();
    _syncTurnableToPage(clamped, animate: animate);
    SubtleAudioEffects.playPageTurn(enabled: widget.soundEnabled);
  }

  void _toggleBookmark() {
    setState(() {
      _bookmarkedPage = _bookmarkedPage == _currentPage ? null : _currentPage;
    });
    _saveState();
    if (widget.vibrationEnabled) HapticFeedback.selectionClick();
    SubtleAudioEffects.playTap(enabled: widget.soundEnabled);
  }

  void _toggleSecondaryBookmark() {
    setState(() {
      _secondaryBookmarkPage =
          _secondaryBookmarkPage == _currentPage ? null : _currentPage;
    });
    _saveState();
    if (widget.vibrationEnabled) HapticFeedback.selectionClick();
    SubtleAudioEffects.playTap(enabled: widget.soundEnabled);
  }

  void _onPointerDown(PointerDownEvent e, bool isLandscape) {
    _pointerDownPos = e.localPosition;
    _pointerCurrentPos = e.localPosition;
    _movedDuringTouch = false;
    if (!isLandscape && _currentPage < totalPages) {
      setState(() => _isPortraitDragging = true);
    }
  }

  void _onPointerMove(PointerMoveEvent e, bool isLandscape) {
    final start = _pointerDownPos;
    if (start == null) return;
    _pointerCurrentPos = e.localPosition;
    if ((e.localPosition - start).distance > 14.0) {
      _movedDuringTouch = true;
    }
    if (!isLandscape && _currentPage < totalPages) {
      setState(() => _isPortraitDragging = true);
    }
  }

  void _onPointerUp() {
    if (_pointerDownPos != null && !_movedDuringTouch) {
      setState(() => _showBottomBar = !_showBottomBar);
      _saveState();
    } else if (_movedDuringTouch && _showBottomBar) {
      setState(() => _showBottomBar = false);
      _saveState();
    }
    setState(() {
      _pointerDownPos = null;
      _pointerCurrentPos = null;
      _movedDuringTouch = false;
      _isPortraitDragging = false;
    });
  }

  SurahInfo _surahForPage(int page) {
    SurahInfo res = kSurahs.first;
    for (final s in kSurahs) {
      if (s.startPage <= page) {
        res = s;
      } else {
        break;
      }
    }
    return res;
  }

  JuzInfo _juzForPage(int page) {
    JuzInfo res = kJuzList.first;
    for (final j in kJuzList) {
      if (j.startPage <= page) {
        res = j;
      } else {
        break;
      }
    }
    return res;
  }

  Widget _buildSingleSheet(int pageNumber, PageThemePalette palette) {
    return MushafSingleSheet(
      pageNumber: pageNumber,
      surahName: _surahForPage(pageNumber).name,
      juzTitle: _juzForPage(pageNumber).title,
      palette: palette,
      scale: _pageScale,
      wirdRead: _wirdReadToday,
      wirdGoal: _dailyWirdGoalPages,
    );
  }

  @override
  Widget build(BuildContext context) {
    final PageThemePalette palette = PageThemePalette.fromHueAndShade(
      hue: _themeHue,
      shade: _themeShade,
    );

    final Orientation orientation = MediaQuery.of(context).orientation;
    final bool isLandscape = orientation == Orientation.landscape;
    final int nextPortraitPage = (_currentPage + 1).clamp(1, totalPages);

    final bool hasBookmarkOnCurrent = _bookmarkedPage == _currentPage;
    final bool hasSecondaryOnCurrent = _secondaryBookmarkPage == _currentPage;

    const double juzBoxWidth = 114.0;
    const double bookmarkBesideJuzLeft = 16.0 + juzBoxWidth + 4.0;

    return Scaffold(
      backgroundColor: palette.paper,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;

          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (e) => _onPointerDown(e, isLandscape),
            onPointerMove: (e) => _onPointerMove(e, isLandscape),
            onPointerUp: (_) => _onPointerUp(),
            onPointerCancel: (_) {
              setState(() {
                _pointerDownPos = null;
                _pointerCurrentPos = null;
                _movedDuringTouch = false;
                _isPortraitDragging = false;
              });
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                SizedBox(
                  width: width,
                  height: height,
                  child: TurnablePage(
                    key: ValueKey('turnable_$_turnableResetCounter'),
                    pageCount: totalPages,
                    controller: _flipController,
                    textDirection: TextDirection.rtl,
                    pageViewMode:
                        isLandscape ? PageViewMode.double : PageViewMode.single,
                    onPageChanged: _handleTurnablePageChanged,
                    settings: FlipSettings(
                      flippingTime: 360,
                      swipeDistance: 40.0,
                      cornerTriggerAreaSize: 0.25,
                      drawShadow: true,
                      showCenterShadow: true,
                      enableEasing: true,
                      enableInertia: true,
                    ),
                    builder: (context, pageIndex, pageConstraints) {
                      final int pageNumber =
                          (pageIndex + 1).clamp(1, totalPages);
                      return _buildSingleSheet(pageNumber, palette);
                    },
                  ),
                ),
                if (!isLandscape &&
                    _isPortraitDragging &&
                    _currentPage < totalPages)
                  IgnorePointer(
                    child: _PortraitTurningNextPageSurface(
                      width: width,
                      height: height,
                      startPos: _pointerDownPos,
                      currentPos: _pointerCurrentPos,
                      child: _buildSingleSheet(nextPortraitPage, palette),
                    ),
                  ),
                if (hasBookmarkOnCurrent)
                  _RedBookmarkCordOverlay(
                    pageHeight: height,
                    dropRatio: _ribbonDropRatio,
                    onDropRatioChanged: (newRatio) {
                      setState(() => _ribbonDropRatio = newRatio);
                    },
                    onDragEnd: _saveState,
                    onTap: _toggleBookmark,
                  ),
                Positioned(
                  top: isPortrait ? MediaQuery.of(context).padding.top + 2 : 3,
                  left: bookmarkBesideJuzLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TopQuickChip(
                        icon: Icons.bookmark,
                        color: hasBookmarkOnCurrent
                            ? _softBookmarkRed
                            : palette.outerFrame,
                        bgColor: palette.paper,
                        borderColor: const Color(0xFFE67E22),
                        tooltip: hasBookmarkOnCurrent
                            ? 'إزالة الحبل الأحمر'
                            : 'إنزال الحبل الأحمر',
                        onTap: _toggleBookmark,
                      ),
                      if (_bookmarkedPage != null &&
                          !hasBookmarkOnCurrent) ...[
                        const SizedBox(width: 2),
                        _TopQuickChip(
                          icon: Icons.turned_in,
                          color: _softBookmarkRed,
                          bgColor: palette.paper,
                          borderColor: palette.outerFrame,
                          tooltip:
                              'الانتقال إلى الحبل الأحمر (ص $_bookmarkedPage)',
                          onTap: () => _jumpToPage(_bookmarkedPage!),
                        ),
                      ],
                    ],
                  ),
                ),
                if (_showBottomBar)
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: _FloatingBottomBar(
                      palette: palette,
                      currentPage: _currentPage,
                      isLandscapeSpread: isLandscape,
                      hasSecondaryBookmark: hasSecondaryOnCurrent,
                      secondaryBookmarkPage: _secondaryBookmarkPage,
                      wirdRead: _wirdReadToday,
                      wirdGoal: _dailyWirdGoalPages,
                      onJumpPage: (p) => _jumpToPage(p, animate: false),
                      onOpenSurahs: () => _openSurahs(palette),
                      onOpenJuz: () => _openJuz(palette),
                      onOpenWird: _openWird,
                      onToggleSecondaryBookmark: _toggleSecondaryBookmark,
                      onJumpSecondaryBookmark: _secondaryBookmarkPage == null
                          ? null
                          : () => _jumpToPage(_secondaryBookmarkPage!,
                              animate: true),
                      onOpenScale: () => _openScale(palette),
                      onOpenTheme: () => _openThemeCustomizer(palette),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
