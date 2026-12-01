import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_data.dart';
import '../main.dart';

class AdhanHomeTab extends StatefulWidget {
  final bool soundEnabled;
  final bool vibrationEnabled;
  final ValueChanged<bool>? onSoundChanged;
  final ValueChanged<bool>? onVibrationChanged;

  const AdhanHomeTab({
    super.key,
    required this.soundEnabled,
    required this.vibrationEnabled,
    this.onSoundChanged,
    this.onVibrationChanged,
  });

  @override
  State<AdhanHomeTab> createState() => _AdhanHomeTabState();
}

class _AdhanHomeTabState extends State<AdhanHomeTab> {
  static const List<String> _prayerNames = [
    'الفجر',
    'الشروق',
    'الظهر',
    'العصر',
    'المغرب',
    'العشاء',
  ];

  static const Map<String, List<String>> _cityTimings = {
    'الرياض': ['04:58', '06:21', '11:51', '14:52', '17:13', '18:43'],
    'مكة المكرمة': ['05:24', '06:44', '12:22', '15:27', '17:48', '19:18'],
    'المدينة المنورة': ['05:22', '06:45', '12:20', '15:20', '17:40', '19:10'],
    'جدة': ['05:27', '06:47', '12:25', '15:30', '17:51', '19:21'],
    'الدمام': ['04:45', '06:06', '11:36', '14:35', '16:55', '18:25'],
    'القاهرة': ['04:48', '06:16', '11:54', '14:50', '17:04', '18:24'],
    'عمّان': ['04:42', '06:05', '11:38', '14:27', '16:38', '17:59'],
    'دبي': ['05:06', '06:24', '12:04', '15:03', '17:22', '18:52'],
  };

  String _selectedCity = 'الرياض';
  int _fajrOffsetMinutes = 0;
  int _maghribOffsetMinutes = 0;
  bool _adhanNotificationsEnabled = true;
  bool _preAdhanReminderEnabled = false;
  DateTime? _lastSyncedAt;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      final savedCity = prefs.getString('adhan_city');
      if (savedCity != null && _cityTimings.containsKey(savedCity)) {
        _selectedCity = savedCity;
      }
      _fajrOffsetMinutes = prefs.getInt('adhan_fajr_offset') ?? 0;
      _maghribOffsetMinutes = prefs.getInt('adhan_maghrib_offset') ?? 0;
      _adhanNotificationsEnabled =
          prefs.getBool('adhan_notifications_enabled') ?? true;
      _preAdhanReminderEnabled =
          prefs.getBool('pre_adhan_reminder_enabled') ?? false;
      final millis = prefs.getInt('adhan_last_synced_ms');
      if (millis != null) {
        _lastSyncedAt = DateTime.fromMillisecondsSinceEpoch(millis);
      }
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('adhan_city', _selectedCity);
    await prefs.setInt('adhan_fajr_offset', _fajrOffsetMinutes);
    await prefs.setInt('adhan_maghrib_offset', _maghribOffsetMinutes);
    await prefs.setBool(
        'adhan_notifications_enabled', _adhanNotificationsEnabled);
    await prefs.setBool('pre_adhan_reminder_enabled', _preAdhanReminderEnabled);
    if (_lastSyncedAt != null) {
      await prefs.setInt(
          'adhan_last_synced_ms', _lastSyncedAt!.millisecondsSinceEpoch);
    }
  }

  DateTime _prayerDateTimeForIndex(int index, DateTime referenceDate) {
    final baseList =
        _cityTimings[_selectedCity] ?? _cityTimings['الرياض']!;
    final parts = baseList[index].split(':');
    int hour = int.tryParse(parts[0]) ?? 12;
    int minute = int.tryParse(parts[1]) ?? 0;

    DateTime dt = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
      hour,
      minute,
    );

    if (index == 0 && _fajrOffsetMinutes != 0) {
      dt = dt.add(Duration(minutes: _fajrOffsetMinutes));
    } else if (index == 4 && _maghribOffsetMinutes != 0) {
      dt = dt.add(Duration(minutes: _maghribOffsetMinutes));
    }
    return dt;
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDuration(Duration diff) {
    final totalMinutes = diff.inMinutes.abs();
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0) {
      return '$hours س و $mins د';
    }
    return '$mins د';
  }

  ({String name, DateTime time, Duration remaining}) _nextPrayerInfo() {
    for (int i = 0; i < _prayerNames.length; i++) {
      final candidate = _prayerDateTimeForIndex(i, _now);
      if (candidate.isAfter(_now)) {
        return (
          name: _prayerNames[i],
          time: candidate,
          remaining: candidate.difference(_now),
        );
      }
    }
    final nextFajr =
        _prayerDateTimeForIndex(0, _now.add(const Duration(days: 1)));
    return (
      name: _prayerNames.first,
      time: nextFajr,
      remaining: nextFajr.difference(_now),
    );
  }

  void _refreshTimings() {
    setState(() {
      _now = DateTime.now();
      _lastSyncedAt = _now;
    });
    _savePrefs();
    SubtleAudioEffects.playTap(enabled: widget.soundEnabled);
    if (widget.vibrationEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  String _buildSyncStatusText(DateTime effectiveDate) {
    final formatted = _formatTime(effectiveDate);
    return 'آخر تحديث للمواقيت: $formatted • المدينة: $_selectedCity';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nextInfo = _nextPrayerInfo();

    // تأمين قيمة DateTime غير قابلة لـ null لتمريرها بأمان (السطر 291)
    final DateTime guaranteedSyncDate = _lastSyncedAt ?? _now;
    final String syncSummary = _buildSyncStatusText(guaranteedSyncDate);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'مواقيت الصلاة — $_selectedCity',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          tooltip: 'تحديث المواقيت',
                          onPressed: _refreshTimings,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'الصلاة القادمة: ${nextInfo.name} (${_formatTime(nextInfo.time)}) — متبقي ${_formatDuration(nextInfo.remaining)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      syncSummary,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 1,
              child: Column(
                children: List.generate(_prayerNames.length, (index) {
                  final dt = _prayerDateTimeForIndex(index, _now);
                  final isNext = _prayerNames[index] == nextInfo.name &&
                      _formatTime(dt) == _formatTime(nextInfo.time);
                  return ListTile(
                    dense: true,
                    selected: isNext,
                    leading: Icon(
                      isNext ? Icons.notifications_active : Icons.access_time,
                    ),
                    title: Text(
                      _prayerNames[index],
                      style: TextStyle(
                        fontWeight:
                            isNext ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: Text(
                      _formatTime(dt),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'إعدادات المدينة والتنبيهات',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCity,
                      decoration: const InputDecoration(
                        labelText: 'المدينة',
                        border: OutlineInputBorder(),
                      ),
                      items: _cityTimings.keys
                          .map(
                            (city) => DropdownMenuItem<String>(
                              value: city,
                              child: Text(city),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setState(() => _selectedCity = val);
                        _savePrefs();
                      },
                    ),
                    const SizedBox(height: 12),
                    Text('تعديل وقت الفجر: $_fajrOffsetMinutes دقيقة'),
                    Slider(
                      min: -30,
                      max: 30,
                      divisions: 60,
                      value: _fajrOffsetMinutes.toDouble(),
                      onChanged: (v) {
                        setState(() => _fajrOffsetMinutes = v.round());
                        _savePrefs();
                      },
                    ),
                    Text('تعديل وقت المغرب: $_maghribOffsetMinutes دقيقة'),
                    Slider(
                      min: -30,
                      max: 30,
                      divisions: 60,
                      value: _maghribOffsetMinutes.toDouble(),
                      onChanged: (v) {
                        setState(() => _maghribOffsetMinutes = v.round());
                        _savePrefs();
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('تنبيهات الأذان'),
                      value: _adhanNotificationsEnabled,
                      onChanged: (v) {
                        setState(() => _adhanNotificationsEnabled = v);
                        _savePrefs();
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('تذكير قبل الأذان'),
                      value: _preAdhanReminderEnabled,
                      onChanged: (v) {
                        setState(() => _preAdhanReminderEnabled = v);
                        _savePrefs();
                      },
                    ),
                    if (widget.onSoundChanged != null)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('المؤثرات الصوتية'),
                        value: widget.soundEnabled,
                        onChanged: widget.onSoundChanged,
                      ),
                    if (widget.onVibrationChanged != null)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('الاهتزاز اللمسي'),
                        value: widget.vibrationEnabled,
                        onChanged: widget.onVibrationChanged,
                      ),
                    const SizedBox(height: 6),
                    Text(
                      kAppDisclaimer,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
