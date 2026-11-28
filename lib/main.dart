import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/islamic_models.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const Ayyh111QuranApp());
}

/// مؤثرات صوتية ولمسية خفيفة مشتركة مع التبويبات والواجهة
class SubtleAudioEffects {
  SubtleAudioEffects._();

  static Future<void> _haptic(
    Future<void> Function() action, {
    bool enabled = true,
  }) async {
    if (!enabled) return;
    try {
      await action();
    } catch (_) {}
  }

  static Future<void> playTap({
    bool enabled = true,
    bool completed = false,
  }) async {
    await _haptic(
      completed ? HapticFeedback.mediumImpact : HapticFeedback.selectionClick,
      enabled: enabled,
    );
  }

  static Future<void> playClick({
    bool enabled = true,
    bool completed = false,
  }) async {
    await playTap(enabled: enabled, completed: completed);
  }

  static Future<void> playSoft({
    bool enabled = true,
    bool completed = false,
  }) async {
    await _haptic(
      completed ? HapticFeedback.mediumImpact : HapticFeedback.lightImpact,
      enabled: enabled,
    );
  }

  static Future<void> playPageTurn({
    bool enabled = true,
    bool completed = false,
  }) async {
    await _haptic(
      completed ? HapticFeedback.mediumImpact : HapticFeedback.lightImpact,
      enabled: enabled,
    );
  }

  static Future<void> playSuccess({
    bool enabled = true,
    bool completed = true,
  }) async {
    await _haptic(
      HapticFeedback.mediumImpact,
      enabled: enabled && (completed || true),
    );
  }

  static Future<void> playToggle({
    bool enabled = true,
    bool completed = false,
  }) async {
    await _haptic(
      completed ? HapticFeedback.mediumImpact : HapticFeedback.selectionClick,
      enabled: enabled,
    );
  }

  static Future<void> playAlert({
    bool enabled = true,
    bool completed = false,
  }) async {
    await _haptic(
      HapticFeedback.heavyImpact,
      enabled: enabled,
    );
  }
}

class Ayyh111QuranApp extends StatelessWidget {
  const Ayyh111QuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ayyh111',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'sans-serif',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          brightness: Brightness.light,
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: QuranReaderHomePage(),
      ),
    );
  }
}

class QuranReaderHomePage extends StatefulWidget {
  const QuranReaderHomePage({super.key});

  @override
  State<QuranReaderHomePage> createState() => _QuranReaderHomePageState();
}

class _QuranReaderHomePageState extends State<QuranReaderHomePage>
    with TickerProviderStateMixin {
  static const int _totalPages = 604;

  Map<int, QuranPageData> _pagesMap = const <int, QuranPageData>{};
  List<HisnCategory> _hisnCategories = <HisnCategory>[];
  bool _isLoading = true;

  int _currentPage = 1;
  int? _bookmarkedPage = 1;
  bool _showRibbon = true;
  bool _controlsVisible = true;
  bool _showKhatmaBanner = true;
  bool _warmPaperTheme = true;

  // تحريك قلب الصفحة في الوضع الأفقي فقط
  late final AnimationController _landscapeFlipController;
  double _landscapeDragProgress = 0.0;

  // تحريك تقليب الورقة في الوضع العمودي (محفوظ دون تعديل في حركته)
  late final PageController _portraitPageController;

  @override
  void initState() {
    super.initState();
    _portraitPageController = PageController(initialPage: _currentPage - 1);
    _landscapeFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(() {
        setState(() {});
      });
    _loadIslamicData();
  }

  Future<void> _loadIslamicData() async {
    final loadedPages = await LocalIslamicRepository.instance.loadQuranPages();
    final dynamic loadedHisnRaw =
        await LocalIslamicRepository.instance.loadHisnAlMuslim();

    final List<HisnCategory> normalizedHisn = loadedHisnRaw is Iterable
        ? loadedHisnRaw.whereType<HisnCategory>().toList()
        : <HisnCategory>[];

    if (!mounted) return;
    setState(() {
      _pagesMap = loadedPages is Map<int, QuranPageData>
          ? loadedPages
          : const <int, QuranPageData>{};
      _hisnCategories = normalizedHisn;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _portraitPageController.dispose();
    _landscapeFlipController.dispose();
    super.dispose();
  }

  Color get _paperColor =>
      _warmPaperTheme ? const Color(0xFFFBF5E6) : const Color(0xFFFFFFFF);

  Color get _borderGoldColor => const Color(0xFFB88B2A);
  Color get _borderGreenColor => const Color(0xFF1E5631);

  void _goToPage(int pageNumber, {bool animatePortrait = true}) {
    final int clamped = pageNumber.clamp(1, _totalPages);
    setState(() {
      _currentPage = clamped;
    });
    if (_portraitPageController.hasClients) {
      if (animatePortrait) {
        _portraitPageController.animateToPage(
          clamped - 1,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      } else {
        _portraitPageController.jumpToPage(clamped - 1);
      }
    }
  }

  void _toggleControls() {
    SubtleAudioEffects.playTap();
    setState(() {
      _controlsVisible = !_controlsVisible;
    });
  }

  void _toggleBookmarkOnCurrentPage() {
    SubtleAudioEffects.playToggle();
    setState(() {
      if (_bookmarkedPage == _currentPage) {
        _bookmarkedPage = null;
        _showRibbon = false;
      } else {
        _bookmarkedPage = _currentPage;
        _showRibbon = true;
      }
    });
  }

  void _onLandscapeHorizontalDragUpdate(DragUpdateDetails details) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width <= 0) return;
    setState(() {
      _landscapeDragProgress =
          (_landscapeDragProgress + (details.delta.dx / (width * 0.45)))
              .clamp(-1.0, 1.0);
    });
  }

  void _onLandscapeHorizontalDragEnd(DragEndDetails details) {
    final double vx = details.primaryVelocity ?? 0.0;
    if (_landscapeDragProgress < -0.28 || vx < -350) {
      _animateLandscapeStep(forward: true);
    } else if (_landscapeDragProgress > 0.28 || vx > 350) {
      _animateLandscapeStep(forward: false);
    } else {
      setState(() {
        _landscapeDragProgress = 0.0;
      });
    }
  }

  Future<void> _animateLandscapeStep({required bool forward}) async {
    SubtleAudioEffects.playPageTurn();
    final int step = forward ? 2 : -2;
    final int targetPage = (_currentPage + step).clamp(1, _totalPages);
    _landscapeFlipController.forward(from: 0.0);
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (!mounted) return;
    setState(() {
      _currentPage = targetPage;
      _landscapeDragProgress = 0.0;
    });
    if (_portraitPageController.hasClients) {
      _portraitPageController.jumpToPage(_currentPage - 1);
    }
    _landscapeFlipController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final Orientation orientation = MediaQuery.orientationOf(context);
    final double topInset = MediaQuery.paddingOf(context).top;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF181A18),
        body: Stack(
          children: [
            // المحتوى الرئيسي للمصحف (أسفل شريط الإشعارات تماماً)
            Padding(
              padding: EdgeInsets.only(top: topInset),
              child: Column(
                children: [
                  if (_showKhatmaBanner) _buildKhatmaHeaderBar(),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFD4A843),
                            ),
                          )
                        : orientation == Orientation.landscape
                            ? _buildLandscapeTwoPageSpread()
                            : _buildPortraitSinglePageView(),
                  ),
                ],
              ),
            ),

            // الحبل الأحمر والعلامة المرجعية (تعمل في كلا الوضعين)
            if (_showRibbon && _bookmarkedPage != null)
              _buildRedBookmarkRibbon(topInset: topInset),

            // قائمة التحكم العائمة (تعمل وتستجيب للنقر بوضوح)
            if (_controlsVisible)
              _buildFloatingControlBar(context, orientation),
          ],
        ),
      ),
    );
  }

  Widget _buildKhatmaHeaderBar() {
    final int currentJuz = (((_currentPage - 1) ~/ 20) + 1).clamp(1, 30);
    final QuranPageData? page = _pagesMap[_currentPage];
    final String surahLabel = (page != null &&
            page.verses.isNotEmpty &&
            page.verses.first.surahName.isNotEmpty)
        ? page.verses.first.surahName
        : 'المصحف الشريف';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF233327),
        border: Border(
          bottom: BorderSide(color: Color(0xFF9C7A2C), width: 1.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book_rounded,
              color: Color(0xFFE5BE63), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'ختمة القرآن • $surahLabel • الجزء $currentJuz • صفحة $_currentPage',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFFDF8EC),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          InkWell(
            onTap: () {
              SubtleAudioEffects.playTap();
              setState(() {
                _showKhatmaBanner = false;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close, color: Color(0xFFD9C79E), size: 16),
            ),
          ),
        ],
      ),
    );
  }

  /// الوضع العمودي: يحافظ على تقليب الأوراق الحالي دون المساس به
  Widget _buildPortraitSinglePageView() {
    return PageView.builder(
      controller: _portraitPageController,
      itemCount: _totalPages,
      onPageChanged: (index) {
        SubtleAudioEffects.playPageTurn();
        setState(() {
          _currentPage = index + 1;
        });
      },
      itemBuilder: (context, index) {
        final int pageNum = index + 1;
        return GestureDetector(
          onTap: _toggleControls,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: _buildQuranPageFrame(
              pageNumber: pageNum,
              isLeftInSpread: false,
            ),
          ),
        );
      },
    );
  }

  /// الوضع الأفقي: صفحتان متقابلتان + طيّة وظل منتصف الكتاب + حركة قلب واضحة
  Widget _buildLandscapeTwoPageSpread() {
    final int rightPageNum = _currentPage.isOdd
        ? _currentPage
        : (_currentPage - 1).clamp(1, _totalPages);
    final int leftPageNum = (rightPageNum + 1).clamp(1, _totalPages);

    final double effectiveFlip = _landscapeFlipController.isAnimating
        ? -_landscapeFlipController.value
        : _landscapeDragProgress;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleControls,
      onHorizontalDragUpdate: _onLandscapeHorizontalDragUpdate,
      onHorizontalDragEnd: _onLandscapeHorizontalDragEnd,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              textDirection: TextDirection.rtl,
              children: [
                Expanded(
                  child: _buildQuranPageFrame(
                    pageNumber: rightPageNum,
                    isRightInSpread: true,
                  ),
                ),
                _buildCenterBookCrease(),
                Expanded(
                  child: _buildQuranPageFrame(
                    pageNumber: leftPageNum,
                    isLeftInSpread: true,
                  ),
                ),
              ],
            ),
            if (effectiveFlip.abs() > 0.005)
              IgnorePointer(
                child: _buildLandscapePageTurnOverlay(
                  progress: effectiveFlip,
                  rightPageNum: rightPageNum,
                  leftPageNum: leftPageNum,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterBookCrease() {
    return SizedBox(
      width: 22,
      height: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              Colors.black.withValues(alpha: 0.36),
              const Color(0xFF6D5320).withValues(alpha: 0.25),
              Colors.black.withValues(alpha: 0.52),
              const Color(0xFF6D5320).withValues(alpha: 0.25),
              Colors.black.withValues(alpha: 0.36),
            ],
            stops: const [0.0, 0.28, 0.5, 0.72, 1.0],
          ),
        ),
        child: CustomPaint(
          painter: _BookCreasePainter(),
        ),
      ),
    );
  }

  Widget _buildLandscapePageTurnOverlay({
    required double progress,
    required int rightPageNum,
    required int leftPageNum,
  }) {
    final bool turningForward = progress < 0;
    final double absP = progress.abs().clamp(0.0, 1.0);
    final double angle = (turningForward ? -1 : 1) * absP * (math.pi * 0.42);

    return Align(
      alignment: turningForward ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.48,
        heightFactor: 1.0,
        child: Transform(
          alignment: turningForward ? Alignment.centerLeft : Alignment.centerRight,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateY(angle),
          child: Container(
            decoration: BoxDecoration(
              color: _paperColor.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _borderGoldColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.32),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Center(
              child: Text(
                turningForward
                    ? 'صفحة ${rightPageNum + 2}'
                    : 'صفحة ${(rightPageNum - 2).clamp(1, _totalPages)}',
                style: const TextStyle(
                  color: Color(0xFF2D2414),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuranPageFrame({
    required int pageNumber,
    bool isRightInSpread = false,
    bool isLeftInSpread = false,
  }) {
    final QuranPageData? pageData = _pagesMap[pageNumber];
    final int juz =
        pageData?.juz ?? (((pageNumber - 1) ~/ 20) + 1).clamp(1, 30);
    final String versesText = (pageData != null && pageData.verses.isNotEmpty)
        ? pageData.verses.map((v) => '${v.text} ﴿${v.ayahNumber}﴾').join(' ')
        : 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ • الصفحة رقم $pageNumber من المصحف الشريف';

    final String headerTitle = (pageData != null &&
            pageData.verses.isNotEmpty &&
            pageData.verses.first.surahName.isNotEmpty)
        ? pageData.verses.first.surahName
        : 'الجزء $juz';

    return Container(
      decoration: BoxDecoration(
        color: _paperColor,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(isLeftInSpread ? 2 : 12),
          bottomRight: Radius.circular(isLeftInSpread ? 2 : 12),
          topLeft: Radius.circular(isRightInSpread ? 2 : 12),
          bottomLeft: Radius.circular(isRightInSpread ? 2 : 12),
        ),
        border: Border.all(color: _borderGoldColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          border: Border.all(
              color: _borderGreenColor.withValues(alpha: 0.55), width: 1.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  headerTitle,
                  style: TextStyle(
                    color: _borderGreenColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'الجزء $juz',
                  style: TextStyle(
                    color: _borderGoldColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  versesText,
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: Color(0xFF1A1916),
                    fontSize: 20,
                    height: 1.9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$pageNumber',
              style: const TextStyle(
                color: Color(0xFF5A4A27),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRedBookmarkRibbon({required double topInset}) {
    final double topStart = topInset + (_showKhatmaBanner ? 42 : 6);
    return Positioned(
      top: topStart,
      left: 28,
      child: IgnorePointer(
        child: SizedBox(
          width: 26,
          height: 145,
          child: CustomPaint(
            painter: _RedBookmarkRibbonPainter(),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingControlBar(
      BuildContext context, Orientation orientation) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 18,
      child: Material(
        elevation: 8,
        color: const Color(0xFF212622).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ControlActionButton(
                icon: Icons.navigate_next,
                label: 'السابق',
                onTap: () => _goToPage(_currentPage -
                    (orientation == Orientation.landscape ? 2 : 1)),
              ),
              _ControlActionButton(
                icon: _bookmarkedPage == _currentPage
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                iconColor: const Color(0xFFE53935),
                label: 'العلامة',
                onTap: _toggleBookmarkOnCurrentPage,
              ),
              _ControlActionButton(
                icon: Icons.format_paint_outlined,
                label: 'الورق',
                onTap: () {
                  SubtleAudioEffects.playToggle();
                  setState(() {
                    _warmPaperTheme = !_warmPaperTheme;
                  });
                },
              ),
              _ControlActionButton(
                icon: Icons.menu_open_rounded,
                label: 'الفهرس',
                onTap: () {
                  SubtleAudioEffects.playTap();
                  _openIndexAndHisnSheet(context);
                },
              ),
              _ControlActionButton(
                icon: Icons.navigate_before,
                label: 'التالي',
                onTap: () => _goToPage(_currentPage +
                    (orientation == Orientation.landscape ? 2 : 1)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openIndexAndHisnSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1F2420),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'الانتقال السريع وحصن المسلم',
                      style: TextStyle(
                        color: Color(0xFFF8F1DF),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in [1, 50, 100, 200, 300, 400, 500, 604])
                      ActionChip(
                        label: Text('صفحة $p'),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _goToPage(p, animatePortrait: false);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'أقسام حصن المسلم المتاحة: ${_hisnCategories.length}',
                  style:
                      const TextStyle(color: Color(0xFFD9C79E), fontSize: 13),
                ),
                if (_bookmarkedPage != null) ...[
                  const SizedBox(height: 8),
                  ActionChip(
                    avatar: const Icon(Icons.bookmark,
                        color: Color(0xFFE53935), size: 18),
                    label: Text('الذهاب إلى العلامة (صفحة $_bookmarkedPage)'),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      setState(() {
                        _showRibbon = true;
                      });
                      _goToPage(_bookmarkedPage!, animatePortrait: false);
                    },
                  ),
                ],
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ControlActionButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final VoidCallback onTap;

  const _ControlActionButton({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: iconColor ?? const Color(0xFFF5E6C4), size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFF5E6C4),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RedBookmarkRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint ribbonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFC62828),
          Color(0xFFE53935),
          Color(0xFF8E0000),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final Path path = Path()
      ..moveTo(size.width * 0.28, 0)
      ..lineTo(size.width * 0.72, 0)
      ..lineTo(size.width * 0.72, size.height * 0.78)
      ..lineTo(size.width * 0.50, size.height)
      ..lineTo(size.width * 0.28, size.height * 0.78)
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.45), 4, false);
    canvas.drawPath(path, ribbonPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BookCreasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = const Color(0xFF3E2B0E).withValues(alpha: 0.45)
      ..strokeWidth = 1.2;

    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
