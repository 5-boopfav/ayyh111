import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class _SurahInfo {
  final int number;
  final String name;
  final int startPage;
  final int versesCount;

  const _SurahInfo({
    required this.number,
    required this.name,
    required this.startPage,
    required this.versesCount,
  });
}

const List<_SurahInfo> _kQuranSurahs = <_SurahInfo>[
  _SurahInfo(number: 1, name: 'الفاتحة', startPage: 1, versesCount: 7),
  _SurahInfo(number: 2, name: 'البقرة', startPage: 2, versesCount: 286),
  _SurahInfo(number: 3, name: 'آل عمران', startPage: 50, versesCount: 200),
  _SurahInfo(number: 4, name: 'النساء', startPage: 77, versesCount: 176),
  _SurahInfo(number: 5, name: 'المائدة', startPage: 106, versesCount: 120),
  _SurahInfo(number: 6, name: 'الأنعام', startPage: 128, versesCount: 165),
  _SurahInfo(number: 7, name: 'الأعراف', startPage: 151, versesCount: 206),
  _SurahInfo(number: 8, name: 'الأنفال', startPage: 177, versesCount: 75),
  _SurahInfo(number: 9, name: 'التوبة', startPage: 187, versesCount: 129),
  _SurahInfo(number: 10, name: 'يونس', startPage: 208, versesCount: 109),
  _SurahInfo(number: 11, name: 'هود', startPage: 221, versesCount: 123),
  _SurahInfo(number: 12, name: 'يوسف', startPage: 235, versesCount: 111),
  _SurahInfo(number: 13, name: 'الرعد', startPage: 249, versesCount: 43),
  _SurahInfo(number: 14, name: 'إبراهيم', startPage: 255, versesCount: 52),
  _SurahInfo(number: 15, name: 'الحجر', startPage: 262, versesCount: 99),
  _SurahInfo(number: 16, name: 'النحل', startPage: 267, versesCount: 128),
  _SurahInfo(number: 17, name: 'الإسراء', startPage: 282, versesCount: 111),
  _SurahInfo(number: 18, name: 'الكهف', startPage: 293, versesCount: 110),
  _SurahInfo(number: 19, name: 'مريم', startPage: 305, versesCount: 98),
  _SurahInfo(number: 20, name: 'طه', startPage: 312, versesCount: 135),
  _SurahInfo(number: 21, name: 'الأنبياء', startPage: 322, versesCount: 112),
  _SurahInfo(number: 22, name: 'الحج', startPage: 332, versesCount: 78),
  _SurahInfo(number: 23, name: 'المؤمنون', startPage: 342, versesCount: 118),
  _SurahInfo(number: 24, name: 'النور', startPage: 350, versesCount: 64),
  _SurahInfo(number: 25, name: 'الفرقان', startPage: 359, versesCount: 77),
  _SurahInfo(number: 26, name: 'الشعراء', startPage: 367, versesCount: 227),
  _SurahInfo(number: 27, name: 'النمل', startPage: 377, versesCount: 93),
  _SurahInfo(number: 28, name: 'القصص', startPage: 385, versesCount: 88),
  _SurahInfo(number: 29, name: 'العنكبوت', startPage: 396, versesCount: 69),
  _SurahInfo(number: 30, name: 'الروم', startPage: 404, versesCount: 60),
  _SurahInfo(number: 31, name: 'لقمان', startPage: 411, versesCount: 34),
  _SurahInfo(number: 32, name: 'السجدة', startPage: 415, versesCount: 30),
  _SurahInfo(number: 33, name: 'الأحزاب', startPage: 418, versesCount: 73),
  _SurahInfo(number: 34, name: 'سبأ', startPage: 428, versesCount: 54),
  _SurahInfo(number: 35, name: 'فاطر', startPage: 434, versesCount: 45),
  _SurahInfo(number: 36, name: 'يس', startPage: 440, versesCount: 83),
  _SurahInfo(number: 37, name: 'الصافات', startPage: 446, versesCount: 182),
  _SurahInfo(number: 38, name: 'ص', startPage: 453, versesCount: 88),
  _SurahInfo(number: 39, name: 'الزمر', startPage: 458, versesCount: 75),
  _SurahInfo(number: 40, name: 'غافر', startPage: 467, versesCount: 85),
  _SurahInfo(number: 41, name: 'فصلت', startPage: 477, versesCount: 54),
  _SurahInfo(number: 42, name: 'الشورى', startPage: 483, versesCount: 53),
  _SurahInfo(number: 43, name: 'الزخرف', startPage: 489, versesCount: 89),
  _SurahInfo(number: 44, name: 'الدخان', startPage: 496, versesCount: 59),
  _SurahInfo(number: 45, name: 'الجاثية', startPage: 499, versesCount: 37),
  _SurahInfo(number: 46, name: 'الأحقاف', startPage: 502, versesCount: 35),
  _SurahInfo(number: 47, name: 'محمد', startPage: 507, versesCount: 38),
  _SurahInfo(number: 48, name: 'الفتح', startPage: 511, versesCount: 29),
  _SurahInfo(number: 49, name: 'الحجرات', startPage: 515, versesCount: 18),
  _SurahInfo(number: 50, name: 'ق', startPage: 518, versesCount: 45),
  _SurahInfo(number: 51, name: 'الذاريات', startPage: 520, versesCount: 60),
  _SurahInfo(number: 52, name: 'الطور', startPage: 523, versesCount: 49),
  _SurahInfo(number: 53, name: 'النجم', startPage: 526, versesCount: 62),
  _SurahInfo(number: 54, name: 'القمر', startPage: 528, versesCount: 55),
  _SurahInfo(number: 55, name: 'الرحمن', startPage: 531, versesCount: 78),
  _SurahInfo(number: 56, name: 'الواقعة', startPage: 534, versesCount: 96),
  _SurahInfo(number: 57, name: 'الحديد', startPage: 537, versesCount: 29),
  _SurahInfo(number: 58, name: 'المجادلة', startPage: 542, versesCount: 22),
  _SurahInfo(number: 59, name: 'الحشر', startPage: 545, versesCount: 24),
  _SurahInfo(number: 60, name: 'الممتحنة', startPage: 549, versesCount: 13),
  _SurahInfo(number: 61, name: 'الصف', startPage: 551, versesCount: 14),
  _SurahInfo(number: 62, name: 'الجمعة', startPage: 553, versesCount: 11),
  _SurahInfo(number: 63, name: 'المنافقون', startPage: 554, versesCount: 11),
  _SurahInfo(number: 64, name: 'التغابن', startPage: 556, versesCount: 18),
  _SurahInfo(number: 65, name: 'الطلاق', startPage: 558, versesCount: 12),
  _SurahInfo(number: 66, name: 'التحريم', startPage: 560, versesCount: 12),
  _SurahInfo(number: 67, name: 'الملك', startPage: 562, versesCount: 30),
  _SurahInfo(number: 68, name: 'القلم', startPage: 564, versesCount: 52),
  _SurahInfo(number: 69, name: 'الحاقة', startPage: 566, versesCount: 52),
  _SurahInfo(number: 70, name: 'المعارج', startPage: 568, versesCount: 44),
  _SurahInfo(number: 71, name: 'نوح', startPage: 570, versesCount: 28),
  _SurahInfo(number: 72, name: 'الجن', startPage: 572, versesCount: 28),
  _SurahInfo(number: 73, name: 'المزمل', startPage: 574, versesCount: 20),
  _SurahInfo(number: 74, name: 'المدثر', startPage: 575, versesCount: 56),
  _SurahInfo(number: 75, name: 'القيامة', startPage: 577, versesCount: 40),
  _SurahInfo(number: 76, name: 'الإنسان', startPage: 578, versesCount: 31),
  _SurahInfo(number: 77, name: 'المرسلات', startPage: 580, versesCount: 50),
  _SurahInfo(number: 78, name: 'النبأ', startPage: 582, versesCount: 40),
  _SurahInfo(number: 79, name: 'النازعات', startPage: 583, versesCount: 46),
  _SurahInfo(number: 80, name: 'عبس', startPage: 585, versesCount: 42),
  _SurahInfo(number: 81, name: 'التكوير', startPage: 586, versesCount: 29),
  _SurahInfo(number: 82, name: 'الانفطار', startPage: 587, versesCount: 19),
  _SurahInfo(number: 83, name: 'المطففين', startPage: 587, versesCount: 36),
  _SurahInfo(number: 84, name: 'الانشقاق', startPage: 589, versesCount: 25),
  _SurahInfo(number: 85, name: 'البروج', startPage: 590, versesCount: 22),
  _SurahInfo(number: 86, name: 'الطارق', startPage: 591, versesCount: 17),
  _SurahInfo(number: 87, name: 'الأعلى', startPage: 591, versesCount: 19),
  _SurahInfo(number: 88, name: 'الغاشية', startPage: 592, versesCount: 26),
  _SurahInfo(number: 89, name: 'الفجر', startPage: 593, versesCount: 30),
  _SurahInfo(number: 90, name: 'البلد', startPage: 594, versesCount: 20),
  _SurahInfo(number: 91, name: 'الشمس', startPage: 595, versesCount: 15),
  _SurahInfo(number: 92, name: 'الليل', startPage: 595, versesCount: 21),
  _SurahInfo(number: 93, name: 'الضحى', startPage: 596, versesCount: 11),
  _SurahInfo(number: 94, name: 'الشرح', startPage: 596, versesCount: 8),
  _SurahInfo(number: 95, name: 'التين', startPage: 597, versesCount: 8),
  _SurahInfo(number: 96, name: 'العلق', startPage: 597, versesCount: 19),
  _SurahInfo(number: 97, name: 'القدر', startPage: 598, versesCount: 5),
  _SurahInfo(number: 98, name: 'البينة', startPage: 598, versesCount: 8),
  _SurahInfo(number: 99, name: 'الزلزلة', startPage: 599, versesCount: 8),
  _SurahInfo(number: 100, name: 'العاديات', startPage: 599, versesCount: 11),
  _SurahInfo(number: 101, name: 'القارعة', startPage: 600, versesCount: 11),
  _SurahInfo(number: 102, name: 'التكاثر', startPage: 600, versesCount: 8),
  _SurahInfo(number: 103, name: 'العصر', startPage: 601, versesCount: 3),
  _SurahInfo(number: 104, name: 'الهمزة', startPage: 601, versesCount: 9),
  _SurahInfo(number: 105, name: 'الفيل', startPage: 601, versesCount: 5),
  _SurahInfo(number: 106, name: 'قريش', startPage: 602, versesCount: 4),
  _SurahInfo(number: 107, name: 'الماعون', startPage: 602, versesCount: 7),
  _SurahInfo(number: 108, name: 'الكوثر', startPage: 602, versesCount: 3),
  _SurahInfo(number: 109, name: 'الكافرون', startPage: 603, versesCount: 6),
  _SurahInfo(number: 110, name: 'النصر', startPage: 603, versesCount: 3),
  _SurahInfo(number: 111, name: 'المسد', startPage: 603, versesCount: 5),
  _SurahInfo(number: 112, name: 'الإخلاص', startPage: 604, versesCount: 4),
  _SurahInfo(number: 113, name: 'الفلق', startPage: 604, versesCount: 5),
  _SurahInfo(number: 114, name: 'الناس', startPage: 604, versesCount: 6),
];

const List<int> _kJuzStartPages = <int>[
  1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
  201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
  402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
];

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
  static const int _totalPages = 604;

  late final PageController _pageController;
  int _currentPage = 1;
  int _dailyGoal = 20;
  int _readToday = 0;
  int? _bookmarkedPage;
  bool _showControls = true;
  bool _wirdCompletedNotified = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPage = (prefs.getInt('current_page') ?? 1).clamp(1, _totalPages);
    final savedGoal = (prefs.getInt('daily_wird_goal') ?? 20).clamp(1, 604);
    final savedDate = prefs.getString('wird_date') ?? '';
    final savedRead =
        savedDate == _todayKey() ? (prefs.getInt('wird_read_today') ?? 0) : 0;
    final savedBookmark = prefs.getInt('bookmarked_page');
    final savedControls = prefs.getBool('show_bottom_bar') ?? true;

    if (!mounted) return;
    setState(() {
      _currentPage = savedPage;
      _dailyGoal = savedGoal;
      _readToday = savedRead;
      _bookmarkedPage = savedBookmark;
      _showControls = savedControls;
      _wirdCompletedNotified = _readToday >= _dailyGoal;
    });

    if (_pageController.hasClients) {
      _pageController.jumpToPage(savedPage - 1);
    }

    _notifyParent();
  }

  void _notifyParent() {
    widget.onProgressChanged?.call(
      _currentPage,
      _readToday,
      _dailyGoal,
      _showControls,
    );
  }

  void _triggerTapFeedback({bool completed = false}) {
    SubtleAudioEffects.playTap(
      enabled: widget.soundEnabled,
      completed: completed,
    );
    if (widget.vibrationEnabled) {
      if (completed) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _triggerPageTurnFeedback() {
    SubtleAudioEffects.playPageTurn(enabled: widget.soundEnabled);
    if (widget.vibrationEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _persistProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('current_page', _currentPage);
    await prefs.setInt('daily_wird_goal', _dailyGoal);
    await prefs.setString('wird_date', _todayKey());
    await prefs.setInt('wird_read_today', _readToday);
    await prefs.setBool('show_bottom_bar', _showControls);
    if (_bookmarkedPage != null) {
      await prefs.setInt('bookmarked_page', _bookmarkedPage!);
    } else {
      await prefs.remove('bookmarked_page');
    }
  }

  Future<void> _onPageChanged(int index) async {
    final int newPage = (index + 1).clamp(1, _totalPages);
    final int delta = newPage > _currentPage ? (newPage - _currentPage) : 0;

    _triggerPageTurnFeedback();

    bool justCompletedWird = false;
    setState(() {
      _currentPage = newPage;
      if (delta > 0) {
        _readToday = (_readToday + delta).clamp(0, _totalPages);
        if (_readToday >= _dailyGoal && !_wirdCompletedNotified) {
          _wirdCompletedNotified = true;
          justCompletedWird = true;
        }
      }
    });

    if (justCompletedWird) {
      _triggerTapFeedback(completed: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ما شاء الله! أتممت وردك اليومي ($_dailyGoal صفحات)'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    await _persistProgress();
    _notifyParent();
  }

  Future<void> _goToPage(int page) async {
    final int target = page.clamp(1, _totalPages);
    _triggerTapFeedback();
    setState(() {
      _currentPage = target;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    }
    await _persistProgress();
    _notifyParent();
  }

  Future<void> _toggleBookmark() async {
    final bool isCurrentlyMarked = _bookmarkedPage == _currentPage;
    _triggerTapFeedback(completed: !isCurrentlyMarked);
    setState(() {
      _bookmarkedPage = isCurrentlyMarked ? null : _currentPage;
    });
    await _persistProgress();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCurrentlyMarked
                ? 'تمت إزالة العلامة المرجعية'
                : 'تم حفظ العلامة المرجعية عند صفحة $_currentPage',
          ),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _jumpToBookmark() async {
    if (_bookmarkedPage == null) return;
    await _goToPage(_bookmarkedPage!);
  }

  void _toggleControls() {
    _triggerTapFeedback();
    setState(() {
      _showControls = !_showControls;
    });
    _persistProgress();
    _notifyParent();
  }

  _SurahInfo _surahForPage(int page) {
    _SurahInfo current = _kQuranSurahs.first;
    for (final s in _kQuranSurahs) {
      if (s.startPage <= page) {
        current = s;
      } else {
        break;
      }
    }
    return current;
  }

  int _juzForPage(int page) {
    int juz = 1;
    for (int i = 0; i < _kJuzStartPages.length; i++) {
      if (_kJuzStartPages[i] <= page) {
        juz = i + 1;
      } else {
        break;
      }
    }
    return juz;
  }

  void _openSurahIndexSheet() {
    _triggerTapFeedback();
    String query = '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFAF6EE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = query.trim().isEmpty
                ? _kQuranSurahs
                : _kQuranSurahs
                    .where((s) =>
                        s.name.contains(query.trim()) ||
                        '${s.number}'.contains(query.trim()))
                    .toList();

            return Directionality(
              textDirection: TextDirection.rtl,
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.72,
                minChildSize: 0.45,
                maxChildSize: 0.9,
                builder: (_, scrollController) {
                  return Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'فهرس السور',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4D3E),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: TextField(
                          onChanged: (v) => setSheetState(() => query = v),
                          decoration: InputDecoration(
                            hintText: 'ابحث باسم السورة أو رقمها...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  const BorderSide(color: Colors.black12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final surah = filtered[idx];
                            final isSelected =
                                _surahForPage(_currentPage).number ==
                                    surah.number;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isSelected
                                    ? const Color(0xFF1B4D3E)
                                    : const Color(0xFFE7DFCE),
                                child: Text(
                                  '${surah.number}',
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1B4D3E),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              title: Text(
                                'سورة ${surah.name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text('${surah.versesCount} آية'),
                              trailing: Text(
                                'ص ${surah.startPage}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF8C621E),
                                ),
                              ),
                              onTap: () async {
                                Navigator.of(sheetCtx).pop();
                                await _goToPage(surah.startPage);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _openJuzSheet() {
    _triggerTapFeedback();
    final int activeJuz = _juzForPage(_currentPage);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF6EE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'أجزاء القرآن الكريم',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B4D3E),
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: 30,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.55,
                    ),
                    itemBuilder: (_, index) {
                      final int juzNum = index + 1;
                      final int startPage = _kJuzStartPages[index];
                      final bool isCurrent = juzNum == activeJuz;
                      return InkWell(
                        onTap: () async {
                          Navigator.of(sheetCtx).pop();
                          await _goToPage(startPage);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFF1B4D3E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCurrent
                                  ? const Color(0xFF1B4D3E)
                                  : const Color(0xFFD6C7A8),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'الجزء $juzNum',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isCurrent
                                      ? Colors.white
                                      : const Color(0xFF1B4D3E),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'صفحة $startPage',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isCurrent
                                      ? Colors.white70
                                      : const Color(0xFF7A5A24),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openWirdSheet() {
    _triggerTapFeedback();
    int tempGoal = _dailyGoal;
    int tempRead = _readToday;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF6EE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final double progress =
                (tempRead / (tempGoal <= 0 ? 1 : tempGoal)).clamp(0.0, 1.0);
            final bool completed = tempRead >= tempGoal;

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'إدارة الورد اليومي',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B4D3E),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'هدف الورد اليومي:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                _triggerTapFeedback();
                                setSheetState(() {
                                  tempGoal = (tempGoal - 1).clamp(1, 604);
                                });
                              },
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              '$tempGoal صفحة',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                _triggerTapFeedback();
                                setSheetState(() {
                                  tempGoal = (tempGoal + 1).clamp(1, 604);
                                });
                              },
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'المقروء اليوم:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                _triggerTapFeedback();
                                setSheetState(() {
                                  tempRead = (tempRead - 1).clamp(0, 604);
                                });
                              },
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              '$tempRead صفحة',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                _triggerTapFeedback();
                                setSheetState(() {
                                  tempRead = (tempRead + 1).clamp(0, 604);
                                });
                              },
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: const Color(0xFFE5DEC9),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          completed
                              ? const Color(0xFF1E7E34)
                              : const Color(0xFF1B4D3E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      completed
                          ? 'تم إنجاز الورد اليومي بالكامل (${(progress * 100).round()}%)'
                          : 'نسبة الإنجاز اليومي: ${(progress * 100).round()}%',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: completed
                            ? const Color(0xFF1E7E34)
                            : const Color(0xFF4A4A4A),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final bool nowCompleted = tempRead >= tempGoal;
                        _triggerTapFeedback(completed: nowCompleted);
                        setState(() {
                          _dailyGoal = tempGoal;
                          _readToday = tempRead;
                          _wirdCompletedNotified = nowCompleted;
                        });
                        await _persistProgress();
                        _notifyParent();
                        if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('حفظ الورد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B4D3E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRedThreadOverlay(int pageNumber) {
    if (_bookmarkedPage != pageNumber) {
      return const SizedBox.shrink();
    }
    return Positioned(
      top: 0,
      left: 26,
      child: IgnorePointer(
        child: SizedBox(
          width: 28,
          height: 140,
          child: CustomPaint(
            painter: _RedBookmarkThreadPainter(),
          ),
        ),
      ),
    );
  }

  Widget _buildPageSurface(int pageNumber) {
    final surah = _surahForPage(pageNumber);
    final juz = _juzForPage(pageNumber);
    final double wirdRatio =
        (_readToday / (_dailyGoal <= 0 ? 1 : _dailyGoal)).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: _toggleControls,
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF8EC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFC8A152), width: 1.8),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'سورة ${surah.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B4D3E),
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'الجزء $juz',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8C621E),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16, color: Color(0xFFE3D3B2)),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'صفحة $pageNumber من $_totalPages',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2421),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'سورة ${surah.name} • الجزء $juz',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF5A5243),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: 220,
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: wirdRatio,
                                  minHeight: 7,
                                  backgroundColor: const Color(0xFFEDE4D0),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF1B4D3E),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'الورد اليومي: $_readToday / $_dailyGoal صفحة',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6B614F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  '$pageNumber',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF7A5A24),
                  ),
                ),
              ],
            ),
          ),
          _buildRedThreadOverlay(pageNumber),
        ],
      ),
    );
  }

  Widget _buildQuickActionBar() {
    final bool hasBookmark = _bookmarkedPage != null;
    final bool currentIsBookmarked = _bookmarkedPage == _currentPage;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1B4D3E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _BarActionItem(
            icon: Icons.format_list_bulleted,
            label: 'الفهرس',
            onTap: _openSurahIndexSheet,
          ),
          _BarActionItem(
            icon: Icons.grid_view_rounded,
            label: 'الأجزاء',
            onTap: _openJuzSheet,
          ),
          _BarActionItem(
            icon: Icons.auto_stories,
            label: 'الورد',
            onTap: _openWirdSheet,
          ),
          _BarActionItem(
            icon: currentIsBookmarked
                ? Icons.bookmark
                : Icons.bookmark_add_outlined,
            label: 'علامة',
            iconColor: currentIsBookmarked ? const Color(0xFFFF6B6B) : Colors.white,
            onTap: _toggleBookmark,
          ),
          _BarActionItem(
            icon: Icons.bookmark_added,
            label: hasBookmark ? 'ص $_bookmarkedPage' : 'الرجوع',
            iconColor: hasBookmark ? const Color(0xFFFFD166) : Colors.white54,
            onTap: hasBookmark ? _jumpToBookmark : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surah = _surahForPage(_currentPage);
    final juz = _juzForPage(_currentPage);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: const Color(0xFFFAF6EE),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'سورة ${surah.name} • الجزء $juz • صفحة $_currentPage',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF1B4D3E),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'إظهار/إخفاء أدوات المصحف',
                    onPressed: _toggleControls,
                    icon: Icon(
                      _showControls ? Icons.tune : Icons.tune_outlined,
                      color: const Color(0xFF1B4D3E),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _totalPages,
                onPageChanged: _onPageChanged,
                itemBuilder: (_, index) => _buildPageSurface(index + 1),
              ),
            ),
            if (_showControls) _buildQuickActionBar(),
          ],
        ),
      ),
    );
  }
}

class _BarActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback? onTap;

  const _BarActionItem({
    required this.icon,
    required this.label,
    this.iconColor = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: onTap == null ? Colors.white54 : Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RedBookmarkThreadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint threadPaint = Paint()
      ..color = const Color(0xFFD62828)
      ..style = PaintingStyle.fill;

    final Path path = Path()
      ..moveTo(size.width * 0.30, 0)
      ..lineTo(size.width * 0.70, 0)
      ..lineTo(size.width * 0.70, size.height * 0.78)
      ..lineTo(size.width * 0.50, size.height)
      ..lineTo(size.width * 0.30, size.height * 0.78)
      ..close();

    canvas.drawShadow(path, Colors.black26, 3, false);
    canvas.drawPath(path, threadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
