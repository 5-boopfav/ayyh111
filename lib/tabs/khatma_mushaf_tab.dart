import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mushaf_flip/mushaf_flip_kit.dart';

typedef MushafProgressCallback = void Function(
  int page,
  int completedPages,
  int dailyWirdPages,
  bool isCompleted,
);

class KhatmaMushafTab extends StatefulWidget {
  const KhatmaMushafTab({
    super.key,
    this.totalPages = 604,
    this.surahNames = const [
      'الفاتحة',
      'البقرة',
      'آل عمران',
      'النساء',
      'المائدة',
      'الأنعام',
      'الأعراف',
    ],
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.onProgressChanged,
  });

  final int totalPages;
  final List<String> surahNames;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final MushafProgressCallback? onProgressChanged;

  @override
  State<KhatmaMushafTab> createState() => _KhatmaMushafTabState();
}

class _KhatmaMushafTabState extends State<KhatmaMushafTab> {
  static const String _prefCurrentPageKey = 'mushaf_current_page';
  static const String _prefBookmarkPageKey = 'mushaf_bookmark_page';
  static const String _prefDailyWirdKey = 'mushaf_daily_wird_pages';
  static const String _prefThemeIndexKey = 'mushaf_theme_index';

  late final MushafFlipController _flipController;

  int _currentPage = 0;
  int? _bookmarkedPage;
  int _dailyWirdPages = 20;
  int _themeIndex = 0;

  @override
  void initState() {
    super.initState();
    _flipController = MushafFlipController(initialPage: 0);
    _loadSavedState();
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _triggerFlipFeedback() {
    if (widget.soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
    if (widget.vibrationEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void _emitProgress(int page) {
    final completedPages = (page + 1).clamp(0, widget.totalPages);
    final isCompleted =
        completedPages >= _dailyWirdPages || completedPages >= widget.totalPages;
    widget.onProgressChanged?.call(
      page,
      completedPages,
      _dailyWirdPages,
      isCompleted,
    );
  }

  Future<void> _loadSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPage = (prefs.getInt(_prefCurrentPageKey) ?? 0)
        .clamp(0, widget.totalPages - 1);
    final savedBookmark = prefs.getInt(_prefBookmarkPageKey);
    final savedWird = prefs.getInt(_prefDailyWirdKey) ?? 20;
    final savedTheme = (prefs.getInt(_prefThemeIndexKey) ?? 0).clamp(0, 2);

    if (!mounted) return;
    setState(() {
      _currentPage = savedPage;
      _bookmarkedPage = savedBookmark;
      _dailyWirdPages = savedWird;
      _themeIndex = savedTheme;
    });
    await _flipController.jumpToPage(savedPage);
    if (!mounted) return;
    _emitProgress(savedPage);
  }

  Future<void> _saveCurrentPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefCurrentPageKey, page);
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_bookmarkedPage == _currentPage) {
        _bookmarkedPage = null;
      } else {
        _bookmarkedPage = _currentPage;
      }
    });
    if (_bookmarkedPage == null) {
      await prefs.remove(_prefBookmarkPageKey);
    } else {
      await prefs.setInt(_prefBookmarkPageKey, _bookmarkedPage!);
    }
  }

  Future<void> _cycleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _themeIndex = (_themeIndex + 1) % 3;
    });
    await prefs.setInt(_prefThemeIndexKey, _themeIndex);
  }

  Future<void> _adjustDailyWird(int delta) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dailyWirdPages = (_dailyWirdPages + delta).clamp(1, 100);
    });
    await prefs.setInt(_prefDailyWirdKey, _dailyWirdPages);
    _emitProgress(_currentPage);
  }

  Color get _paperColor {
    switch (_themeIndex) {
      case 1:
        return const Color(0xFFF3EAD8);
      case 2:
        return const Color(0xFF1B1D1C);
      default:
        return const Color(0xFFFAF6EC);
    }
  }

  Color get _inkColor {
    return _themeIndex == 2 ? const Color(0xFFF2ECE1) : const Color(0xFF1E1B16);
  }

  Color get _frameColor {
    return _themeIndex == 2 ? const Color(0xFFB89246) : const Color(0xFF8C6223);
  }

  int get _juzNumber => ((_currentPage ~/ 20) + 1).clamp(1, 30);

  String get _surahLabel {
    if (widget.surahNames.isEmpty) return 'السورة';
    return widget.surahNames[_currentPage % widget.surahNames.length];
  }

  List<String> _candidateAssetPaths(int pageIndex) {
    final oneBased = pageIndex + 1;
    final padded3 = oneBased.toString().padLeft(3, '0');
    final padded4 = oneBased.toString().padLeft(4, '0');

    final names = <String>[
      '$oneBased',
      padded3,
      'page_$oneBased',
      'page_$padded3',
      'page_$padded4',
      'mushaf_$oneBased',
      'mushaf_$padded3',
      'quran_$oneBased',
      'quran_$padded3',
    ];

    final folders = <String>[
      'assets/images/quran',
      'assets',
      'assets/pages',
      'assets/mushaf',
      'assets/quran',
      'assets/images',
    ];

    const extensions = ['png', 'jpg', 'jpeg', 'webp'];

    final paths = <String>[];
    for (final folder in folders) {
      for (final name in names) {
        for (final ext in extensions) {
          paths.add('$folder/$name.$ext');
        }
      }
    }
    return paths;
  }

  Widget _buildPageImageWithFallback(
    int pageIndex,
    int juzForPage,
    String surahForPage,
  ) {
    final candidates = _candidateAssetPaths(pageIndex);

    Widget tryCandidate(int idx) {
      if (idx >= candidates.length) {
        return Center(
          child: Text(
            'صفحة المصحف ${pageIndex + 1}\n$surahForPage • الجزء $juzForPage\nلم يتم العثور على ملف الصورة في assets',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _inkColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }

      return Image.asset(
        candidates[idx],
        fit: BoxFit.fill,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return tryCandidate(idx + 1);
        },
      );
    }

    return tryCandidate(0);
  }

  Widget _buildSingleMushafPage(BuildContext context, int pageIndex) {
    final isBookmarked = _bookmarkedPage == pageIndex;
    final juzForPage = ((pageIndex ~/ 20) + 1).clamp(1, 30);
    final surahForPage = widget.surahNames.isEmpty
        ? 'السورة'
        : widget.surahNames[pageIndex % widget.surahNames.length];

    return SizedBox.expand(
      child: Container(
        color: _paperColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: _frameColor, width: 2.0),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                padding: const EdgeInsets.all(6.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'الجزء $juzForPage',
                          style: TextStyle(
                            color: _inkColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          surahForPage,
                          style: TextStyle(
                            color: _inkColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'صفحة ${pageIndex + 1}',
                          style: TextStyle(
                            color: _inkColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: SizedBox.expand(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6.0),
                          child: _buildPageImageWithFallback(
                            pageIndex,
                            juzForPage,
                            surahForPage,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isBookmarked)
              Positioned(
                top: 0,
                left: 24,
                child: GestureDetector(
                  onTap: _toggleBookmark,
                  child: Container(
                    width: 14,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD32F2F),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(6),
                        bottomRight: Radius.circular(6),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final bookMode =
        isLandscape ? MushafBookMode.doublePage : MushafBookMode.singlePage;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _paperColor,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(label: Text('$_surahLabel • الجزء $_juzNumber')),
                    Chip(label: Text('الورد: $_dailyWirdPages ص')),
                    IconButton(
                      tooltip: 'تقليل الورد',
                      onPressed: () => _adjustDailyWird(-1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    IconButton(
                      tooltip: 'زيادة الورد',
                      onPressed: () => _adjustDailyWird(1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                    IconButton(
                      tooltip: 'العلامة المرجعية',
                      onPressed: _toggleBookmark,
                      icon: Icon(
                        _bookmarkedPage == _currentPage
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        color: const Color(0xFFD32F2F),
                      ),
                    ),
                    IconButton(
                      tooltip: 'تبديل الثيم',
                      onPressed: _cycleTheme,
                      icon: const Icon(Icons.palette_outlined),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, flipConstraints) {
                    final double availableW = flipConstraints.hasBoundedWidth &&
                            flipConstraints.maxWidth.isFinite
                        ? flipConstraints.maxWidth
                        : MediaQuery.sizeOf(context).width;
                    final double availableH = flipConstraints.hasBoundedHeight &&
                            flipConstraints.maxHeight.isFinite
                        ? flipConstraints.maxHeight
                        : MediaQuery.sizeOf(context).height;

                    return SizedBox(
                      width: availableW,
                      height: availableH,
                      child: MushafFlipView(
                        controller: _flipController,
                        pageCount: widget.totalPages,
                        initialPage: _currentPage,
                        textDirection: TextDirection.rtl,
                        bookMode: bookMode,
                        width: availableW,
                        height: availableH,
                        constraints: BoxConstraints.tightFor(
                          width: availableW,
                          height: availableH,
                        ),
                        fillAvailableSpace: true,
                        pageBackColor: _paperColor,
                        onPageChanged: (page) {
                          setState(() {
                            _currentPage = page;
                          });
                          _triggerFlipFeedback();
                          _saveCurrentPage(page);
                          _emitProgress(page);
                        },
                        pageBuilder: (context, index) {
                          if (!isLandscape) {
                            return _buildSingleMushafPage(context, index);
                          }
                          final nextIndex = (index + 1) < widget.totalPages
                              ? index + 1
                              : index;
                          return Row(
                            children: [
                              Expanded(
                                child: _buildSingleMushafPage(context, index),
                              ),
                              Expanded(
                                child: _buildSingleMushafPage(
                                  context,
                                  nextIndex,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
