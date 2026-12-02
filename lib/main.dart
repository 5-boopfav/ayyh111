import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tabs/adhan_tab.dart';
import 'tabs/athkar_tab.dart';
import 'tabs/khatma_mushaf_tab.dart' as mushaf_tab;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BahmadApp());
}

class BahmadApp extends StatelessWidget {
  const BahmadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مصحف وأذان بحمد',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF1B6B88),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainThreeTabShell(),
      ),
    );
  }
}

/// مؤثرات صوتية خفيفة مدمجة في Flutter بدون الاعتماد على حزم خارجية
class SubtleAudioEffects {
  SubtleAudioEffects._();

  static void playPageTurn({required bool enabled}) {
    if (!enabled) return;
    try {
      SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static void playTap({
    required bool enabled,
    bool completed = false,
  }) {
    if (!enabled) return;
    try {
      SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }
}

/// خلفية روحانية هادئة منخفضة التباين مستوحاة من الطراز الإسلامي والورق المريح
class SpiritualCalmBackground extends StatelessWidget {
  final Color baseColor;
  final Color accentColor;
  final Widget child;

  const SpiritualCalmBackground({
    super.key,
    required this.baseColor,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(accentColor.withValues(alpha: 0.05), baseColor),
            baseColor,
            Color.alphaBlend(accentColor.withValues(alpha: 0.08), baseColor),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _SpiritualMotifPainter(
          accent: accentColor.withValues(alpha: 0.055),
        ),
        child: child,
      ),
    );
  }
}

class _SpiritualMotifPainter extends CustomPainter {
  final Color accent;

  _SpiritualMotifPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final double topCenterX = size.width * 0.5;
    const double archTopY = 24.0;
    final double archWidth = math.min(size.width * 0.72, 290.0);

    final Path archPath = Path()
      ..moveTo(topCenterX - archWidth * 0.5, archTopY + 130)
      ..quadraticBezierTo(
        topCenterX - archWidth * 0.52,
        archTopY + 35,
        topCenterX,
        archTopY,
      )
      ..quadraticBezierTo(
        topCenterX + archWidth * 0.52,
        archTopY + 35,
        topCenterX + archWidth * 0.5,
        archTopY + 130,
      );
    canvas.drawPath(archPath, paint);

    final Offset center = Offset(size.width * 0.5, size.height * 0.52);
    const double rOuter = 74.0;
    const double rInner = 42.0;

    for (int rot = 0; rot < 2; rot++) {
      final double baseAngle = rot * (math.pi / 4.0);
      final Path star = Path();
      for (int i = 0; i < 8; i++) {
        final double angle = baseAngle + (i * math.pi / 4.0);
        final double r = i.isEven ? rOuter : rInner;
        final Offset pt = Offset(
          center.dx + math.cos(angle) * r,
          center.dy + math.sin(angle) * r,
        );
        if (i == 0) {
          star.moveTo(pt.dx, pt.dy);
        } else {
          star.lineTo(pt.dx, pt.dy);
        }
      }
      star.close();
      canvas.drawPath(star, paint);
    }

    canvas.drawCircle(center, 22.0, paint);
  }

  @override
  bool shouldRepaint(covariant _SpiritualMotifPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class MainThreeTabShell extends StatefulWidget {
  const MainThreeTabShell({super.key});

  @override
  State<MainThreeTabShell> createState() => _MainThreeTabShellState();
}

class _MainThreeTabShellState extends State<MainThreeTabShell> {
  int _selectedTab = 0;
  int _currentMushafPage = 1;
  int _dailyWirdGoal = 20;
  int _wirdReadToday = 0;
  bool _khatmaControlsVisible = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSharedProgress();
  }

  Future<void> _loadSharedProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _currentMushafPage = (prefs.getInt('current_page') ?? 1).clamp(1, 604);
      _dailyWirdGoal = prefs.getInt('daily_wird_goal') ?? 20;
      _wirdReadToday = prefs.getInt('wird_read_today') ?? 0;
      _khatmaControlsVisible = prefs.getBool('show_bottom_bar') ?? false;
      _soundEnabled = prefs.getBool('app_sound_enabled') ?? true;
      _vibrationEnabled = prefs.getBool('athkar_vibration') ?? true;
    });
  }

  void _syncKhatmaStats(
    int page,
    int readToday,
    int goal,
    bool controlsVisible,
  ) {
    if (!mounted) return;
    setState(() {
      _currentMushafPage = page;
      _wirdReadToday = readToday;
      _dailyWirdGoal = goal;
      _khatmaControlsVisible = controlsVisible;
    });
  }

  Future<void> _setSoundEnabled(bool val) async {
    setState(() => _soundEnabled = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_sound_enabled', val);
    if (val) {
      SubtleAudioEffects.playTap(enabled: true);
    }
  }

  Future<void> _setVibrationEnabled(bool val) async {
    setState(() => _vibrationEnabled = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('athkar_vibration', val);
    if (val) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showNavBar = _selectedTab != 1 || _khatmaControlsVisible;

    return Scaffold(
      body: SpiritualCalmBackground(
        baseColor: const Color(0xFFF6F1E7),
        accentColor: const Color(0xFF1B6B88),
        child: IndexedStack(
          index: _selectedTab,
          children: [
            AdhanHomeTab(
              khatmaPage: _currentMushafPage,
              wirdRead: _wirdReadToday,
              wirdGoal: _dailyWirdGoal,
              soundEnabled: _soundEnabled,
              vibrationEnabled: _vibrationEnabled,
              onToggleSound: _setSoundEnabled,
              onToggleVibration: _setVibrationEnabled,
              onOpenKhatma: () => setState(() => _selectedTab = 1),
              onOpenAthkar: () => setState(() => _selectedTab = 2),
            ),
            mushaf_tab.KhatmaMushafTab(
              soundEnabled: _soundEnabled,
              vibrationEnabled: _vibrationEnabled,
              onProgressChanged: _syncKhatmaStats,
            ),
            AthkarTab(
              soundEnabled: _soundEnabled,
              vibrationEnabled: _vibrationEnabled,
              onToggleSound: _setSoundEnabled,
              onToggleVibration: _setVibrationEnabled,
            ),
          ],
        ),
      ),
      bottomNavigationBar: showNavBar
          ? NavigationBar(
              selectedIndex: _selectedTab,
              onDestinationSelected: (idx) {
                setState(() => _selectedTab = idx);
                if (_vibrationEnabled) {
                  HapticFeedback.selectionClick();
                }
                SubtleAudioEffects.playTap(enabled: _soundEnabled);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.mosque_outlined),
                  selectedIcon: Icon(Icons.mosque),
                  label: 'الأذان',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'الختمة',
                ),
                NavigationDestination(
                  icon: Icon(Icons.volunteer_activism_outlined),
                  selectedIcon: Icon(Icons.volunteer_activism),
                  label: 'الأذكار',
                ),
              ],
            )
          : null,
    );
  }
}
