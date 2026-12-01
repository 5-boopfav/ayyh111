import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _KhatmaMushafTabState extends State<KhatmaMushafTab>
    with SingleTickerProviderStateMixin {
  static const int totalPages = 604;
  static const int _curveSlices = 14;

  static const Color _softBookmarkRed = Color(0xFFC94A4A);
  static const Color _softBookmarkRedLight = Color(0xFFD96B6B);
  static const Color _softBookmarkRedDark = Color(0xFF9E3434);

  late final AnimationController _flipController;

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
  bool _movedDuringTouch = false;

  bool _isDraggingSheet = false;
  bool _turningForward = true;
  double _flipProgress = 0.0;
  double _dragStartX = 0.0;
  double _pullRatioY = 0.18;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(() {
        if (!_isDraggingSheet && mounted) {
          setState(() {
            _flipProgress = _flipController.value;
          });
        }
      });
    _loadState();
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final savedDate = prefs.getString('last_wird_date') ?? today;
    final savedWird =
        savedDate == today ? (prefs.getInt('wird_read_today') ?? 0) : 0;

    if (!mounted) return;
    setState(() {
      _currentPage = (prefs.getInt('current_page') ?? 1).clamp(1, totalPages);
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
    });
    _notifyParent();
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

  void _commitPageTurn(int newPage, {required bool isForward}) {
    final int clamped = newPage.clamp(1, totalPages);
    if (clamped == _currentPage) return;
    setState(() {
      if (isForward && clamped > _currentPage) {
        _advanceWirdOnce();
      }
      _currentPage = clamped;
      _flipProgress = 0.0;
      _isDraggingSheet = false;
    });
    _saveState();
    SubtleAudioEffects.playPageTurn(enabled: widget.soundEnabled);
    if (widget.vibrationEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void _jumpToPage(int page) {
    final int clamped = page.clamp(1, totalPages);
    setState(() {
      _currentPage = clamped;
      _flipProgress = 0.0;
      _isDraggingSheet = false;
    });
    _saveState();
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

  void _onPointerDown(PointerDownEvent e) {
    _pointerDownPos = e.localPosition;
    _movedDuringTouch = false;
  }

  void _onPointerMove(PointerMoveEvent e) {
    final start = _pointerDownPos;
    if (start == null) return;
    if ((e.localPosition - start).distance > 12.0) {
      _movedDuringTouch = true;
      if (_showBottomBar) {
        setState(() => _showBottomBar = false);
        _saveState();
      }
    }
  }

  void _onPointerUp() {
    if (_pointerDownPos != null && !_movedDuringTouch) {
      setState(() => _showBottomBar = !_showBottomBar);
      _saveState();
    }
    _pointerDownPos = null;
    _movedDuringTouch = false;
  }

  void _onSheetDragStart(DragStartDetails details, double height) {
    if (_flipController.isAnimating) {
      _flipController.stop();
    }
    setState(() {
      _isDraggingSheet = true;
      _dragStartX = details.globalPosition.dx;
      _pullRatioY = height > 0
          ? (details.globalPosition.dy / height).clamp(0.05, 0.95)
          : 0.18;
      _flipProgress = 0.0;
    });
  }

  void _onSheetDragUpdate(
    DragUpdateDetails details,
    double width,
    double height,
  ) {
    if (!_isDraggingSheet || width <= 0) return;
    final double dx = details.globalPosition.dx - _dragStartX;
    final double ratioY = height > 0
        ? (details.globalPosition.dy / height).clamp(0.05, 0.95)
        : 0.18;

    if (dx > 0 && _currentPage < totalPages) {
      setState(() {
        _turningForward = true;
        _pullRatioY = ratioY;
        _flipProgress = (dx / (width * 0.85)).clamp(0.0, 1.0);
      });
    } else if (dx < 0 && _currentPage > 1) {
      setState(() {
        _turningForward = false;
        _pullRatioY = ratioY;
        _flipProgress = (-dx / (width * 0.85)).clamp(0.0, 1.0);
      });
    } else {
      setState(() => _flipProgress = 0.0);
    }
  }

  void _onSheetDragEnd(DragEndDetails details) {
    if (!_isDraggingSheet) return;
    _isDraggingSheet = false;

    final int targetPage = _turningForward
        ? (_currentPage + 1).clamp(1, totalPages)
        : (_currentPage - 1).clamp(1, totalPages);

    if (targetPage == _currentPage) {
      _flipController.animateTo(0.0, curve: Curves.easeOutCubic);
      return;
    }

    final double velocity = (details.primaryVelocity ?? 0.0).abs();
    final bool completeTurn = _flipProgress >= 0.38 || velocity > 700;

    if (completeTurn) {
      _flipController.value = _flipProgress;
      _flipController
          .animateTo(
        1.0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      )
          .then((_) {
        if (!mounted) return;
        _commitPageTurn(targetPage, isForward: _turningForward);
        _flipController.reset();
      });
    } else {
      _flipController.value = _flipProgress;
      _flipController
          .animateTo(
        0.0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      )
          .then((_) {
        if (!mounted) return;
        _flipController.reset();
        setState(() => _flipProgress = 0.0);
      });
    }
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

  Widget _buildCenterSpineDivider(PageThemePalette palette) {
    return Container(
      width: 6,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.black.withValues(alpha: 0.16),
            palette.outerFrame.withValues(alpha: 0.55),
            Colors.black.withValues(alpha: 0.20),
          ],
        ),
      ),
    );
  }

  // كتاب مفتوح بجنب يمين وشمال مع ورقة واحدة تنقلب في المنتصف
  Widget _buildLandscapeBookStage({
    required int rightPage,
    required int? leftPage,
    required int? flippingFrontPage,
    required int? flippingBackPage,
    required double flipP,
    required double width,
    required double height,
    required PageThemePalette palette,
  }) {
    final double halfW = (width - 6) * 0.5;
    final double clampedP = flipP.clamp(0.0, 1.0);
    final double lift = math.sin(clampedP * math.pi);
    final bool hasFlippingLeaf =
        flippingFrontPage != null && flippingBackPage != null && clampedP > 0.001;

    final double leafAngle = math.pi * clampedP;
    final bool showBack = clampedP >= 0.5;
    final double topPull = (1.0 - _pullRatioY).clamp(0.1, 0.95);
    final double bendY =
        (_turningForward ? -1.0 : 1.0) * height * 0.025 * lift * topPull;

    return Container(
      color: palette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            children: [
              // الجنب اليمين الثابت
              SizedBox(
                width: halfW,
                height: height,
                child: _buildSingleSheet(rightPage, palette),
              ),
              _buildCenterSpineDivider(palette),
              // الجنب الشمال الثابت
              SizedBox(
                width: halfW,
                height: height,
                child: leftPage != null
                    ? _buildSingleSheet(leftPage, palette)
                    : Container(color: palette.paper),
              ),
            ],
          ),
          // ظل على الجنب الأيسر أثناء مرور الورقة الوسطية فوقه
          if (hasFlippingLeaf)
            Positioned(
              left: 0,
              top: 0,
              width: halfW,
              height: height,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: (0.22 * lift).clamp(0.0, 0.28)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          // الورقة المنفردة التي تنقلب في المنتصف حول محور التجليد الوسطي
          if (hasFlippingLeaf)
            Positioned(
              right: halfW + 3,
              top: 0,
              width: halfW,
              height: height,
              child: Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0013)
                  ..translate(0.0, bendY, 18.0 * lift)
                  ..rotateY(leafAngle),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    showBack
                        ? Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..scale(-1.0, 1.0, 1.0),
                            child: _buildSingleSheet(flippingBackPage, palette),
                          )
                        : _buildSingleSheet(flippingFrontPage, palette),
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withValues(
                                  alpha: (0.24 * lift).clamp(0.0, 0.30)),
                              Colors.white.withValues(
                                  alpha: (0.14 * lift).clamp(0.0, 0.18)),
                              Colors.black.withValues(
                                  alpha: (0.14 * lift).clamp(0.0, 0.18)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurvedTwoSidedLeaf({
    required int frontPage,
    required int backPage,
    required double p,
    required double width,
    required double height,
    required PageThemePalette palette,
  }) {
    final double clampedP = p.clamp(0.0, 1.0);
    final double flexAmount = math.sin(clampedP * math.pi);
    final double sliceW = width / _curveSlices;
    final double topPull = (1.0 - _pullRatioY).clamp(0.1, 0.95);
    final double verticalBend =
        (_turningForward ? -1.0 : 1.0) * height * 0.032 * flexAmount * topPull;

    final List<Widget> sliceWidgets = List.generate(_curveSlices, (i) {
      final double u = (i + 0.5) / _curveSlices;

      final double baseAngle = math.pi * clampedP;
      final double edgeCurl =
          math.pow(u, 1.35).toDouble() * 0.52 * flexAmount;
      final double sliceAngle = (baseAngle + edgeCurl).clamp(0.0, math.pi * 1.15);

      final double archLiftZ =
          math.sin(u * math.pi * 0.78) * 34.0 * flexAmount;
      final double archLiftY =
          -math.pow(u, 1.25).toDouble() * height * 0.028 * flexAmount +
              verticalBend * u;

      final bool isBackFace = sliceAngle >= math.pi * 0.5;
      final int displayPage = isBackFace ? backPage : frontPage;

      final double curveShade =
          (math.sin(u * math.pi) * 0.22 * flexAmount +
                  (isBackFace ? 0.08 * flexAmount : 0.0))
              .clamp(0.0, 0.34);
      final double creaseHighlight =
          (math.exp(-math.pow((u - 0.72) * 5.0, 2)) * 0.16 * flexAmount)
              .clamp(0.0, 0.20);

      final Matrix4 sliceMatrix = Matrix4.identity()
        ..setEntry(3, 2, 0.0014)
        ..translate(0.0, archLiftY, archLiftZ)
        ..rotateY(-sliceAngle);

      final Widget fullFace = isBackFace
          ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..scale(-1.0, 1.0, 1.0),
              child: _buildSingleSheet(displayPage, palette),
            )
          : _buildSingleSheet(displayPage, palette);

      return Positioned(
        left: i * sliceW,
        top: 0,
        width: sliceW + 0.8,
        height: height,
        child: Transform(
          alignment: Alignment.centerRight,
          transform: sliceMatrix,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: width,
              maxWidth: width,
              minHeight: height,
              maxHeight: height,
              child: Transform.translate(
                offset: Offset(-i * sliceW, 0),
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      fullFace,
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: curveShade),
                                Colors.white.withValues(alpha: creaseHighlight),
                                Colors.black.withValues(
                                    alpha: (curveShade * 0.85)
                                        .clamp(0.0, 0.32)),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: sliceWidgets,
      ),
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

    final bool hasBookmarkOnCurrent = _bookmarkedPage == _currentPage;
    final bool hasSecondaryOnCurrent = _secondaryBookmarkPage == _currentPage;

    const double juzBoxWidth = 116.0;
    const double bookmarkBesideJuzLeft = 22.0 + juzBoxWidth + 4.0;

    return Scaffold(
      backgroundColor: palette.paper,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;

          final int nextPage = (_currentPage + 1).clamp(1, totalPages);
          final int prevPage = (_currentPage - 1).clamp(1, totalPages);
          final bool activeTurn = _flipProgress > 0.001 &&
              ((_turningForward && nextPage != _currentPage) ||
                  (!_turningForward && prevPage != _currentPage));

          final int leafFrontPage =
              _turningForward ? _currentPage : prevPage;
          final int leafBackPage =
              _turningForward ? nextPage : _currentPage;
          final double effectiveLeafProgress =
              _turningForward ? _flipProgress : (1.0 - _flipProgress);
          final int underPage = _turningForward ? nextPage : _currentPage;
          final double lift = math.sin(_flipProgress * math.pi);

          final int spreadRight = _currentPage.isOdd
              ? _currentPage
              : (_currentPage - 1).clamp(1, totalPages);
          final int? spreadLeft =
              spreadRight + 1 <= totalPages ? spreadRight + 1 : null;
          final int? nextLeft =
              spreadLeft != null && spreadLeft + 1 <= totalPages
                  ? spreadLeft + 1
                  : null;
          final int? prevRight =
              spreadRight > 1 ? (spreadRight - 2).clamp(1, totalPages) : null;

          final int displayRightPage = activeTurn && _turningForward
              ? (nextLeft ?? spreadRight)
              : (activeTurn && !_turningForward && prevRight != null
                  ? prevRight
                  : spreadRight);
          final int? displayLeftPage = activeTurn && _turningForward
              ? nextLeft
              : (activeTurn && !_turningForward
                  ? spreadRight
                  : spreadLeft);

          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onPointerDown,
            onPointerMove: _onPointerMove,
            onPointerUp: (_) => _onPointerUp(),
            onPointerCancel: (_) {
              _pointerDownPos = null;
              _movedDuringTouch = false;
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) => _onSheetDragStart(d, height),
              onHorizontalDragUpdate: (d) =>
                  _onSheetDragUpdate(d, width, height),
              onHorizontalDragEnd: _onSheetDragEnd,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isLandscape)
                    _buildLandscapeBookStage(
                      rightPage: displayRightPage,
                      leftPage: displayLeftPage,
                      flippingFrontPage: activeTurn
                          ? (_turningForward ? spreadRight : prevRight)
                          : null,
                      flippingBackPage: activeTurn
                          ? (_turningForward ? spreadLeft : spreadRight)
                          : null,
                      flipP: activeTurn
                          ? (_turningForward
                              ? _flipProgress
                              : (1.0 - _flipProgress))
                          : 0.0,
                      width: width,
                      height: height,
                      palette: palette,
                    )
                  else ...[
                    _buildSingleSheet(
                      activeTurn ? underPage : _currentPage,
                      palette,
                    ),
                    if (activeTurn)
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.black.withValues(
                                  alpha: (0.28 * lift).clamp(0.0, 0.34),
                                ),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.55],
                            ),
                          ),
                        ),
                      ),
                    if (activeTurn)
                      _buildCurvedTwoSidedLeaf(
                        frontPage: leafFrontPage,
                        backPage: leafBackPage,
                        p: effectiveLeafProgress,
                        width: width,
                        height: height,
                        palette: palette,
                      ),
                  ],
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
                    top: 3,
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
                        onJumpPage: _jumpToPage,
                        onOpenSurahs: () => _openSurahs(palette),
                        onOpenJuz: () => _openJuz(palette),
                        onOpenWird: _openWird,
                        onToggleSecondaryBookmark: _toggleSecondaryBookmark,
                        onJumpSecondaryBookmark: _secondaryBookmarkPage == null
                            ? null
                            : () => _jumpToPage(_secondaryBookmarkPage!),
                        onOpenScale: () => _openScale(palette),
                        onOpenTheme: () => _openThemeCustomizer(palette),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openThemeCustomizer(PageThemePalette currentPalette) {
    double tempHue = _themeHue;
    double tempShade = _themeShade;
    String tempPresetId = _selectedThemeId;

    showModalBottomSheet(
      context: context,
      backgroundColor: currentPalette.paper,
      isScrollControlled: true,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setLocal) {
              final livePalette = PageThemePalette.fromHueAndShade(
                hue: tempHue,
                shade: tempShade,
              );

              return Container(
                color: livePalette.paper,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ثيم الصفحة (اللون والتدريجة)',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: livePalette.ink,
                          ),
                        ),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: livePalette.background,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: livePalette.accent, width: 1.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kPageThemePresets.map((preset) {
                        final bool selected = tempPresetId == preset.id;
                        final pCol = PageThemePalette.fromHueAndShade(
                          hue: preset.hue,
                          shade: preset.shade,
                        );
                        return ChoiceChip(
                          selected: selected,
                          label: Text(preset.name),
                          selectedColor: pCol.accent.withValues(alpha: 0.22),
                          backgroundColor: pCol.background,
                          labelStyle: TextStyle(
                            color: livePalette.ink,
                            fontWeight:
                                selected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            setLocal(() {
                              tempPresetId = preset.id;
                              tempHue = preset.hue;
                              tempShade = preset.shade;
                            });
                            setState(() {
                              _selectedThemeId = preset.id;
                              _themeHue = preset.hue;
                              _themeShade = preset.shade;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'اللون: ${tempHue.round()}°',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: livePalette.ink,
                      ),
                    ),
                    Slider(
                      min: 0.0,
                      max: 360.0,
                      value: tempHue,
                      activeColor: livePalette.accent,
                      onChanged: (v) {
                        setLocal(() {
                          tempHue = v;
                          tempPresetId = 'custom';
                        });
                        setState(() {
                          _themeHue = v;
                          _selectedThemeId = 'custom';
                        });
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'التدريجة: ${(tempShade * 100).round()}%',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: livePalette.ink,
                      ),
                    ),
                    Slider(
                      min: 0.0,
                      max: 1.0,
                      divisions: 20,
                      value: tempShade,
                      activeColor: livePalette.accent,
                      onChanged: (v) {
                        setLocal(() {
                          tempShade = v;
                          tempPresetId = 'custom';
                        });
                        setState(() {
                          _themeShade = v;
                          _selectedThemeId = 'custom';
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: livePalette.accent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          _saveState();
                          Navigator.pop(ctx);
                        },
                        child: const Text('حفظ الثيم'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _openSurahs(PageThemePalette palette) {
    showModalBottomSheet(
      context: context,
      backgroundColor: palette.paper,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'فهرس السور',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: palette.ink),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: kSurahs.length,
                  separatorBuilder: (_, __) => Divider(
                      height: 1, color: palette.ink.withValues(alpha: 0.12)),
                  itemBuilder: (_, i) {
                    final s = kSurahs[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: palette.ink.withValues(alpha: 0.12),
                        child: Text('${s.number}',
                            style: TextStyle(color: palette.ink, fontSize: 13)),
                      ),
                      title: Text(s.name,
                          style: TextStyle(
                              color: palette.ink, fontWeight: FontWeight.w600)),
                      subtitle: Text(s.revelationType,
                          style: TextStyle(
                              color: palette.ink.withValues(alpha: 0.68))),
                      trailing: Text('ص ${s.startPage}',
                          style: TextStyle(
                              color: palette.ink.withValues(alpha: 0.85))),
                      onTap: () {
                        Navigator.pop(ctx);
                        _jumpToPage(s.startPage);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openJuz(PageThemePalette palette) {
    showModalBottomSheet(
      context: context,
      backgroundColor: palette.paper,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'أجزاء المصحف الثلاثون',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: palette.ink),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: kJuzList.length,
                  separatorBuilder: (_, __) => Divider(
                      height: 1, color: palette.ink.withValues(alpha: 0.12)),
                  itemBuilder: (_, i) {
                    final j = kJuzList[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: palette.ink.withValues(alpha: 0.12),
                        child: Text('${j.number}',
                            style: TextStyle(color: palette.ink, fontSize: 13)),
                      ),
                      title: Text(j.title,
                          style: TextStyle(
                              color: palette.ink, fontWeight: FontWeight.w600)),
                      trailing: Text('تبدأ من ص ${j.startPage}',
                          style: TextStyle(
                              color: palette.ink.withValues(alpha: 0.85))),
                      onTap: () {
                        Navigator.pop(ctx);
                        _jumpToPage(j.startPage);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openWird() {
    int tempGoal = _dailyWirdGoalPages;
    final int khatmaPercent = ((_currentPage / totalPages) * 100).round();
    final int estimatedDays =
        tempGoal > 0 ? ((totalPages - _currentPage) / tempGoal).ceil() : 0;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setLocal) => AlertDialog(
            title: const Text('الختمة والورد اليومي'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    'موضع الختمة الحالي: صفحة $_currentPage من $totalPages ($khatmaPercent%)'),
                const SizedBox(height: 4),
                Text('الورد اليومي: $_wirdReadToday / $tempGoal صفحة'),
                const SizedBox(height: 4),
                Text(
                    'الأيام المتبقية لإتمام الختمة تقريباً: $estimatedDays يوم'),
                const SizedBox(height: 10),
                Slider(
                  min: 1,
                  max: 60,
                  divisions: 59,
                  value: tempGoal.toDouble(),
                  onChanged: (v) => setLocal(() => tempGoal = v.round()),
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء')),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _dailyWirdGoalPages = tempGoal;
                    if (_wirdReadToday > _dailyWirdGoalPages) {
                      _wirdReadToday = _dailyWirdGoalPages;
                    }
                  });
                  _saveState();
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openScale(PageThemePalette palette) {
    double tempScale = _pageScale;
    showModalBottomSheet(
      context: context,
      backgroundColor: palette.paper,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setLocal) => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'حجم عرض الصفحة: ${(tempScale * 100).round()}%',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: palette.ink),
                  ),
                  Slider(
                    min: 0.9,
                    max: 1.25,
                    divisions: 14,
                    value: tempScale,
                    activeColor: palette.accent,
                    onChanged: (v) {
                      setLocal(() => tempScale = v);
                      setState(() => _pageScale = v);
                    },
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.accent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        _saveState();
                        Navigator.pop(ctx);
                      },
                      child: const Text('تم'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopQuickChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final Color borderColor;
  final String tooltip;
  final VoidCallback onTap;

  const _TopQuickChip({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.borderColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: borderColor, width: 1.6),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(2.5),
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }
}

class _RedBookmarkCordOverlay extends StatelessWidget {
  final double pageHeight;
  final double dropRatio;
  final ValueChanged<double> onDropRatioChanged;
  final VoidCallback onDragEnd;
  final VoidCallback onTap;

  const _RedBookmarkCordOverlay({
    required this.pageHeight,
    required this.dropRatio,
    required this.onDropRatioChanged,
    required this.onDragEnd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double usableH = math.max(120.0, pageHeight);
    final double cordLength = (usableH * dropRatio).clamp(64.0, usableH * 0.85);

    return Positioned(
      top: 0,
      left: 72,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
        onVerticalDragUpdate: (details) {
          final double nextLength =
              (cordLength + details.delta.dy).clamp(64.0, usableH * 0.85);
          onDropRatioChanged((nextLength / usableH).clamp(0.14, 0.82));
        },
        onVerticalDragEnd: (_) => onDragEnd(),
        child: CustomPaint(
          size: Size(24, cordLength + 18),
          painter: _RedCordPainter(cordLength: cordLength),
        ),
      ),
    );
  }
}

class _RedCordPainter extends CustomPainter {
  final double cordLength;

  _RedCordPainter({required this.cordLength});

  @override
  void paint(Canvas canvas, Size size) {
    const double cordWidth = 6.0;
    final double centerX = size.width * 0.5;
    final double leftX = centerX - cordWidth * 0.5;
    final double rightX = centerX + cordWidth * 0.5;

    final Path shadowPath = Path()
      ..moveTo(leftX + 1.5, 0)
      ..lineTo(rightX + 1.5, 0)
      ..lineTo(rightX + 1.5, cordLength)
      ..lineTo(centerX + 1.5, cordLength + 11)
      ..lineTo(leftX + 1.5, cordLength)
      ..close();

    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );

    final Paint cordPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(leftX, 0),
        Offset(rightX, 0),
        const [
          _KhatmaMushafTabState._softBookmarkRedDark,
          _KhatmaMushafTabState._softBookmarkRedLight,
          _KhatmaMushafTabState._softBookmarkRed,
        ],
        const [0.0, 0.45, 1.0],
      );

    final Path cordPath = Path()
      ..moveTo(leftX, 0)
      ..lineTo(rightX, 0)
      ..lineTo(rightX, cordLength)
      ..lineTo(centerX, cordLength + 11)
      ..lineTo(leftX, cordLength)
      ..close();

    canvas.drawPath(cordPath, cordPaint);

    canvas.drawCircle(
      Offset(centerX, cordLength + 12),
      2.5,
      Paint()..color = _KhatmaMushafTabState._softBookmarkRedDark,
    );
  }

  @override
  bool shouldRepaint(covariant _RedCordPainter oldDelegate) =>
      oldDelegate.cordLength != cordLength;
}

class _FloatingBottomBar extends StatelessWidget {
  final PageThemePalette palette;
  final int currentPage;
  final bool isLandscapeSpread;
  final bool hasSecondaryBookmark;
  final int? secondaryBookmarkPage;
  final int wirdRead;
  final int wirdGoal;
  final ValueChanged<int> onJumpPage;
  final VoidCallback onOpenSurahs;
  final VoidCallback onOpenJuz;
  final VoidCallback onOpenWird;
  final VoidCallback onToggleSecondaryBookmark;
  final VoidCallback? onJumpSecondaryBookmark;
  final VoidCallback onOpenScale;
  final VoidCallback onOpenTheme;

  const _FloatingBottomBar({
    required this.palette,
    required this.currentPage,
    required this.isLandscapeSpread,
    required this.hasSecondaryBookmark,
    required this.secondaryBookmarkPage,
    required this.wirdRead,
    required this.wirdGoal,
    required this.onJumpPage,
    required this.onOpenSurahs,
    required this.onOpenJuz,
    required this.onOpenWird,
    required this.onToggleSecondaryBookmark,
    required this.onJumpSecondaryBookmark,
    required this.onOpenScale,
    required this.onOpenTheme,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio =
        wirdGoal > 0 ? (wirdRead / wirdGoal).clamp(0.0, 1.0) : 0.0;
    final int khatmaPct = ((currentPage / 604) * 100).round();
    final String modeLabel = isLandscapeSpread ? 'صفحتان' : 'ورقة';

    return Material(
      elevation: 6,
      color: palette.background.withValues(alpha: 0.98),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.ink.withValues(alpha: 0.16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'ص $currentPage ($modeLabel) • الختمة $khatmaPct% • الورد $wirdRead/$wirdGoal',
                  style: TextStyle(
                      fontSize: 11.5, color: palette.ink.withValues(alpha: 0.88)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 1,
                      max: 604,
                      value: currentPage.toDouble().clamp(1, 604),
                      activeColor: palette.accent,
                      onChanged: (v) => onJumpPage(v.round()),
                    ),
                  ),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 4,
                backgroundColor: palette.ink.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
              ),
            ),
            const SizedBox(height: 4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _BarBtn(
                    icon: Icons.menu_book_outlined,
                    label: 'الفهرس',
                    color: palette.ink,
                    onTap: onOpenSurahs,
                  ),
                  _BarBtn(
                    icon: Icons.grid_view_outlined,
                    label: 'الأجزاء',
                    color: palette.ink,
                    onTap: onOpenJuz,
                  ),
                  _BarBtn(
                    icon: Icons.track_changes_outlined,
                    label: 'الورد',
                    color: palette.ink,
                    onTap: onOpenWird,
                  ),
                  _BarBtn(
                    icon: hasSecondaryBookmark
                        ? Icons.bookmark_added
                        : Icons.bookmark_add_outlined,
                    label: 'علامة ٢',
                    color: hasSecondaryBookmark ? palette.accent : palette.ink,
                    onTap: onToggleSecondaryBookmark,
                  ),
                  if (onJumpSecondaryBookmark != null &&
                      secondaryBookmarkPage != null)
                    _BarBtn(
                      icon: Icons.my_location,
                      label: 'ص $secondaryBookmarkPage',
                      color: palette.accent,
                      onTap: onJumpSecondaryBookmark!,
                    ),
                  _BarBtn(
                    icon: Icons.zoom_in_outlined,
                    label: 'الحجم',
                    color: palette.ink,
                    onTap: onOpenScale,
                  ),
                  _BarBtn(
                    icon: Icons.palette_outlined,
                    label: 'الثيم',
                    color: palette.ink,
                    onTap: onOpenTheme,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BarBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10.5, color: color)),
          ],
        ),
      ),
    );
  }
}
