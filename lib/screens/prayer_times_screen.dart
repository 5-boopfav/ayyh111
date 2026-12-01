import 'dart:async';

import 'package:flutter/material.dart';

enum _Prayer {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha,
}

enum _Madhab {
  shafi,
  hanafi,
}

class _CityPreset {
  final String name;
  final List<String> baseTimings;
  final int hanafiAsrExtraMinutes;

  const _CityPreset({
    required this.name,
    required this.baseTimings,
    this.hanafiAsrExtraMinutes = 55,
  });
}

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  static const List<_CityPreset> _cities = <_CityPreset>[
    _CityPreset(
      name: 'الرياض',
      baseTimings: ['04:58', '06:21', '11:51', '14:52', '17:13', '18:43'],
    ),
    _CityPreset(
      name: 'مكة المكرمة',
      baseTimings: ['05:24', '06:44', '12:22', '15:27', '17:48', '19:18'],
    ),
    _CityPreset(
      name: 'المدينة المنورة',
      baseTimings: ['05:22', '06:45', '12:20', '15:20', '17:40', '19:10'],
    ),
    _CityPreset(
      name: 'جدة',
      baseTimings: ['05:27', '06:47', '12:25', '15:30', '17:51', '19:21'],
    ),
    _CityPreset(
      name: 'الدمام',
      baseTimings: ['04:45', '06:06', '11:36', '14:35', '16:55', '18:25'],
    ),
    _CityPreset(
      name: 'القاهرة',
      baseTimings: ['04:48', '06:16', '11:54', '14:50', '17:04', '18:24'],
    ),
    _CityPreset(
      name: 'دبي',
      baseTimings: ['05:06', '06:24', '12:04', '15:03', '17:22', '18:52'],
    ),
    _CityPreset(
      name: 'عمّان',
      baseTimings: ['04:42', '06:05', '11:38', '14:27', '16:38', '17:59'],
    ),
  ];

  int _selectedCityIndex = 0;
  _Madhab _madhab = _Madhab.shafi;
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Map<_Prayer, DateTime> _computePrayerTimes(DateTime targetDate) {
    final city = _cities[_selectedCityIndex];
    final map = <_Prayer, DateTime>{};
    final prayers = _Prayer.values;

    for (int i = 0; i < prayers.length; i++) {
      final parts = city.baseTimings[i].split(':');
      final hour = int.tryParse(parts[0]) ?? 12;
      final minute = int.tryParse(parts[1]) ?? 0;
      DateTime dt = DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
        hour,
        minute,
      );
      if (prayers[i] == _Prayer.asr && _madhab == _Madhab.hanafi) {
        dt = dt.add(Duration(minutes: city.hanafiAsrExtraMinutes));
      }
      map[prayers[i]] = dt;
    }
    return map;
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '--:--';
    final local = time.toLocal();
    final hour24 = local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'م' : 'ص';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute $period';
  }

  String _formatCountdown(Duration duration) {
    if (duration.isNegative) return '00:00:00';
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _prayerArabicName(_Prayer prayer) {
    switch (prayer) {
      case _Prayer.fajr:
        return 'الفجر';
      case _Prayer.sunrise:
        return 'الشروق';
      case _Prayer.dhuhr:
        return 'الظهر';
      case _Prayer.asr:
        return 'العصر';
      case _Prayer.maghrib:
        return 'المغرب';
      case _Prayer.isha:
        return 'العشاء';
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final city = _cities[_selectedCityIndex];
    final todayTimes = _computePrayerTimes(_now);

    _Prayer nextPrayer = _Prayer.fajr;
    DateTime nextPrayerTime =
        _computePrayerTimes(_now.add(const Duration(days: 1)))[_Prayer.fajr]!;

    for (final prayer in _Prayer.values) {
      final candidate = todayTimes[prayer];
      if (candidate != null && candidate.isAfter(_now)) {
        nextPrayer = prayer;
        nextPrayerTime = candidate;
        break;
      }
    }

    final remaining = nextPrayerTime.difference(_now);

    final rows = <({
      _Prayer prayer,
      String title,
      DateTime time,
      IconData icon,
    })>[
      (
        prayer: _Prayer.fajr,
        title: 'الفجر',
        time: todayTimes[_Prayer.fajr]!,
        icon: Icons.wb_twilight,
      ),
      (
        prayer: _Prayer.sunrise,
        title: 'الشروق',
        time: todayTimes[_Prayer.sunrise]!,
        icon: Icons.wb_sunny_outlined,
      ),
      (
        prayer: _Prayer.dhuhr,
        title: 'الظهر',
        time: todayTimes[_Prayer.dhuhr]!,
        icon: Icons.wb_sunny,
      ),
      (
        prayer: _Prayer.asr,
        title: 'العصر',
        time: todayTimes[_Prayer.asr]!,
        icon: Icons.sunny_snowing,
      ),
      (
        prayer: _Prayer.maghrib,
        title: 'المغرب',
        time: todayTimes[_Prayer.maghrib]!,
        icon: Icons.nights_stay_outlined,
      ),
      (
        prayer: _Prayer.isha,
        title: 'العشاء',
        time: todayTimes[_Prayer.isha]!,
        icon: Icons.bedtime,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'مواقيت الصلاة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'المذهب الفقهي للعصر',
            icon: const Icon(Icons.tune),
            onPressed: () {
              setState(() {
                _madhab =
                    _madhab == _Madhab.shafi ? _Madhab.hanafi : _Madhab.shafi;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _madhab == _Madhab.shafi
                        ? 'تم ضبط العصر على جمهور الفقهاء (الشافعي/المالكي/الحنبلي).'
                        : 'تم ضبط العصر على المذهب الحنفي.',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _cities.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = _cities[index];
                    final selected = index == _selectedCityIndex;
                    return ChoiceChip(
                      label: Text(item.name),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _selectedCityIndex = index;
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      '${city.name} • ${_madhab == _Madhab.hanafi ? 'الحنفي' : 'الجمهور'}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'الصلاة القادمة: ${_prayerArabicName(nextPrayer)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatCountdown(remaining),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'موعد الأذان: ${_formatTime(nextPrayerTime)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    final isNext = row.prayer == nextPrayer;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isNext
                            ? primaryColor.withValues(alpha: 0.09)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isNext ? primaryColor : Colors.grey.shade200,
                          width: isNext ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            row.icon,
                            color: isNext ? primaryColor : Colors.grey.shade700,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              row.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                    isNext ? FontWeight.bold : FontWeight.w600,
                                color: isNext ? primaryColor : Colors.black87,
                              ),
                            ),
                          ),
                          Text(
                            _formatTime(row.time),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isNext ? primaryColor : Colors.black87,
                            ),
                          ),
                        ],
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
