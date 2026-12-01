import 'dart:async';

import 'package:flutter/material.dart';

enum _HomePrayer {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

class HomePrayerScreen extends StatefulWidget {
  const HomePrayerScreen({super.key});

  @override
  State<HomePrayerScreen> createState() => _HomePrayerScreenState();
}

class _HomePrayerScreenState extends State<HomePrayerScreen> {
  static const List<String> _riyadhTimings = [
    '04:58',
    '11:51',
    '14:52',
    '17:13',
    '18:43',
  ];

  static const List<String> _makkahTimings = [
    '05:24',
    '12:22',
    '15:27',
    '17:48',
    '19:18',
  ];

  Timer? _ticker;
  DateTime _now = DateTime.now();

  double _latitude = 24.7136;
  double _longitude = 46.6753;

  final Map<_HomePrayer, bool> _alertEnabled = {
    _HomePrayer.fajr: true,
    _HomePrayer.dhuhr: true,
    _HomePrayer.asr: true,
    _HomePrayer.maghrib: true,
    _HomePrayer.isha: true,
  };

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  bool get _isMakkah => (_latitude - 21.3891).abs() < 0.01;

  Map<_HomePrayer, DateTime> _computePrayerTimes(DateTime date) {
    final base = _isMakkah ? _makkahTimings : _riyadhTimings;
    final result = <_HomePrayer, DateTime>{};
    for (int i = 0; i < _HomePrayer.values.length; i++) {
      final parts = base[i].split(':');
      final hour = int.tryParse(parts[0]) ?? 12;
      final minute = int.tryParse(parts[1]) ?? 0;
      result[_HomePrayer.values[i]] = DateTime(
        date.year,
        date.month,
        date.day,
        hour,
        minute,
      );
    }
    return result;
  }

  String _prayerArabicName(_HomePrayer prayer) {
    switch (prayer) {
      case _HomePrayer.fajr:
        return 'صلاة الفجر';
      case _HomePrayer.dhuhr:
        return 'صلاة الظهر';
      case _HomePrayer.asr:
        return 'صلاة العصر';
      case _HomePrayer.maghrib:
        return 'صلاة المغرب';
      case _HomePrayer.isha:
        return 'صلاة العشاء';
    }
  }

  String _shortPrayerName(_HomePrayer prayer) {
    switch (prayer) {
      case _HomePrayer.fajr:
        return 'الفجر';
      case _HomePrayer.dhuhr:
        return 'الظهر';
      case _HomePrayer.asr:
        return 'العصر';
      case _HomePrayer.maghrib:
        return 'المغرب';
      case _HomePrayer.isha:
        return 'العشاء';
    }
  }

  String _formatCountdown(Duration diff) {
    if (diff.isNegative) return '00:00:00';
    final hours = diff.inHours.toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _formatTime12h(DateTime? dt) {
    if (dt == null) return '--:--';
    final local = dt.toLocal();
    final isAm = local.hour < 12;
    int hour12 = local.hour % 12;
    if (hour12 == 0) hour12 = 12;
    final h = hour12.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m ${isAm ? 'ص' : 'م'}';
  }

  @override
  Widget build(BuildContext context) {
    final todayPrayers = _computePrayerTimes(_now);
    const mainPrayers = _HomePrayer.values;

    _HomePrayer nextPrayer = _HomePrayer.fajr;
    DateTime nextPrayerTime =
        _computePrayerTimes(_now.add(const Duration(days: 1)))[_HomePrayer.fajr]!;

    for (final p in mainPrayers) {
      final t = todayPrayers[p];
      if (t != null && t.isAfter(_now)) {
        nextPrayer = p;
        nextPrayerTime = t;
        break;
      }
    }

    final remaining = nextPrayerTime.difference(_now);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'يومك بنور الله',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'تغيير المدينة',
            icon: const Icon(Icons.location_on_outlined),
            onPressed: () {
              setState(() {
                if (_isMakkah) {
                  _latitude = 24.7136;
                  _longitude = 46.6753;
                } else {
                  _latitude = 21.3891;
                  _longitude = 39.8579;
                }
              });
              final city = _isMakkah ? 'مكة المكرمة' : 'الرياض';
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('تم تحديث الموقع إلى: $city')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF4F8CC9),
                  Color(0xFF9EC5E8),
                  Color(0xFFEAF2F8),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  _prayerArabicName(nextPrayer),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatCountdown(remaining),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'متبقي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: List.generate(mainPrayers.length, (index) {
                final p = mainPrayers[index];
                final pTime = todayPrayers[p];
                final isNext = p == nextPrayer;
                final enabled = _alertEnabled[p] ?? true;

                return Container(
                  decoration: BoxDecoration(
                    color: isNext ? const Color(0xFFEBF4FC) : Colors.transparent,
                    border: index < mainPrayers.length - 1
                        ? Border(bottom: BorderSide(color: Colors.grey.shade200))
                        : null,
                  ),
                  child: ListTile(
                    dense: true,
                    leading: IconButton(
                      icon: Icon(
                        enabled
                            ? Icons.notifications_active
                            : Icons.notifications_off_outlined,
                        color: enabled ? const Color(0xFF4F8CC9) : Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _alertEnabled[p] = !enabled;
                        });
                      },
                    ),
                    title: Text(
                      _formatTime12h(pTime),
                      style: TextStyle(
                        fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    trailing: Text(
                      _shortPrayerName(p),
                      style: TextStyle(
                        fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                        fontSize: 16,
                        color: isNext ? const Color(0xFF2B6CB0) : Colors.black87,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
