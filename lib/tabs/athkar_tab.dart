import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_data.dart';
import '../main.dart';

class AthkarTab extends StatefulWidget {
  final bool soundEnabled;
  final bool vibrationEnabled;
  final ValueChanged<bool> onToggleSound;
  final ValueChanged<bool> onToggleVibration;

  const AthkarTab({
    super.key,
    required this.soundEnabled,
    required this.vibrationEnabled,
    required this.onToggleSound,
    required this.onToggleVibration,
  });

  @override
  State<AthkarTab> createState() => _AthkarTabState();
}

class _AthkarTabState extends State<AthkarTab> {
  int _selectedCategoryIndex = 0;
  int _itemIndexInCategory = 0;
  final Map<String, int> _counts = {};

  @override
  void initState() {
    super.initState();
    _selectedCategoryIndex = _suggestCategoryIndexByHour();
    _loadCounts();
  }

  int _suggestCategoryIndexByHour() {
    final int hour = DateTime.now().hour;
    if (hour >= 4 && hour < 12) return 0;
    if (hour >= 15 && hour < 21) return 1;
    return 0;
  }

  Future<void> _loadCounts() async {
    final prefs = await SharedPreferences.getInstance();
    final String today = _todayKey();
    final String savedDate = prefs.getString('athkar_date') ?? today;
    if (savedDate != today) {
      await prefs.setString('athkar_date', today);
    }
    if (!mounted) return;
    setState(() {
      for (final item in kThikrItems) {
        _counts[item.id] =
            savedDate == today ? (prefs.getInt('thikr_${item.id}') ?? 0) : 0;
      }
    });
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _saveCount(String id, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('athkar_date', _todayKey());
    await prefs.setInt('thikr_$id', value);
  }

  void _increment(ThikrItem item) {
    final int current = _counts[item.id] ?? 0;
    if (current >= item.targetCount) return;
    final int next = current + 1;
    final bool completedNow = next >= item.targetCount;
    setState(() => _counts[item.id] = next);
    _saveCount(item.id, next);

    SubtleAudioEffects.playTap(
      enabled: widget.soundEnabled,
      completed: completedNow,
    );

    if (widget.vibrationEnabled) {
      if (completedNow) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
  }

  void _resetCurrentItem(ThikrItem item) {
    setState(() => _counts[item.id] = 0);
    _saveCount(item.id, 0);
    SubtleAudioEffects.playTap(enabled: widget.soundEnabled);
    if (widget.vibrationEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String currentCategory = kThikrCategories[_selectedCategoryIndex];
    final List<ThikrItem> items =
        kThikrItems.where((item) => item.category == currentCategory).toList();
    final int safeIndex =
        items.isEmpty ? 0 : _itemIndexInCategory.clamp(0, items.length - 1);
    final ThikrItem item = items[safeIndex];
    final int count = _counts[item.id] ?? 0;
    final bool done = count >= item.targetCount;
    final double ringProgress =
        item.targetCount > 0 ? (count / item.targetCount).clamp(0.0, 1.0) : 0.0;

    const Color card = Color(0xFFFFFCF6);
    const Color primary = Color(0xFF1B6B88);
    const Color ringTrack = Color(0xFFDCE7EC);
    const Color ink = Color(0xFF1E2421);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          currentCategory,
          style: const TextStyle(
              color: ink, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Center(
              child: Text(
                'الذكر ${safeIndex + 1} من ${items.length}',
                style: TextStyle(
                    color: ink.withValues(alpha: 0.75),
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              itemCount: kThikrCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final bool selected = index == _selectedCategoryIndex;
                return ChoiceChip(
                  label: Text(kThikrCategories[index]),
                  selected: selected,
                  selectedColor: primary.withValues(alpha: 0.18),
                  labelStyle: TextStyle(
                    color: selected ? primary : ink,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedCategoryIndex = index;
                      _itemIndexInCategory = 0;
                    });
                  },
                );
              },
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: done ? null : () => _increment(item),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: card.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ink.withValues(alpha: 0.10)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: primary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 17,
                              height: 1.8,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 172,
                      height: 172,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: 1.0,
                              strokeWidth: 11,
                              color: ringTrack,
                            ),
                          ),
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: ringProgress,
                              strokeWidth: 11,
                              backgroundColor: Colors.transparent,
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(primary),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$count',
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$count/${item.targetCount}',
                                style: TextStyle(
                                  color: ink.withValues(alpha: 0.65),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'الهدف: ${item.targetCount}',
                      style: const TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      done ? 'تم إكمال الذكر بنجاح' : 'اضغط في أي مكان للتسبيح',
                      style: TextStyle(
                        color: done ? primary : ink.withValues(alpha: 0.65),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.outlined(
                          tooltip: 'الذكر السابق',
                          onPressed: safeIndex > 0
                              ? () => setState(
                                  () => _itemIndexInCategory = safeIndex - 1)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: card.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: ink.withValues(alpha: 0.12)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () =>
                                    widget.onToggleSound(!widget.soundEnabled),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.soundEnabled
                                          ? Icons.volume_up
                                          : Icons.volume_off,
                                      color: widget.soundEnabled
                                          ? primary
                                          : ink.withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'صوت',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: widget.soundEnabled
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: widget.soundEnabled
                                            ? primary
                                            : ink.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 18),
                              InkWell(
                                onTap: () => widget
                                    .onToggleVibration(!widget.vibrationEnabled),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.vibrationEnabled
                                          ? Icons.vibration
                                          : Icons.phone_android,
                                      color: widget.vibrationEnabled
                                          ? primary
                                          : ink.withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'اهتزاز',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: widget.vibrationEnabled
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: widget.vibrationEnabled
                                            ? primary
                                            : ink.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 18),
                              InkWell(
                                onTap: () => _resetCurrentItem(item),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.refresh,
                                        color: ink.withValues(alpha: 0.75)),
                                    const SizedBox(height: 2),
                                    Text(
                                      'تصفير',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: ink.withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton.outlined(
                          tooltip: 'الذكر التالي',
                          onPressed: safeIndex < items.length - 1
                              ? () => setState(
                                  () => _itemIndexInCategory = safeIndex + 1)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
