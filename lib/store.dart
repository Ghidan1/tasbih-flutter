import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// One dhikr entry: a preset (built-in) or a custom one the user added.
class Dhikr {
  const Dhikr({
    required this.id,
    required this.name,
    required this.target,
    this.count = 0,
    this.isPreset = true,
  });

  final String id;
  final String name;
  final int target;
  final int count;
  final bool isPreset;

  Dhikr copyWith({int? count, String? name, int? target}) => Dhikr(
        id: id,
        name: name ?? this.name,
        target: target ?? this.target,
        count: count ?? this.count,
        isPreset: isPreset,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'target': target, 'count': count};

  factory Dhikr.fromJson(Map<String, dynamic> json) => Dhikr(
        id: json['id'] as String,
        name: json['name'] as String,
        target: json['target'] as int,
        count: json['count'] as int? ?? 0,
        isPreset: false,
      );
}

/// Built-in adhkar with their usual targets.
const presetDhikrs = <Dhikr>[
  Dhikr(id: 'preset_1', name: 'سبحان الله', target: 33),
  Dhikr(id: 'preset_2', name: 'الحمد لله', target: 33),
  Dhikr(id: 'preset_3', name: 'الله أكبر', target: 33),
  Dhikr(id: 'preset_4', name: 'لا إله إلا الله', target: 100),
  Dhikr(
    id: 'preset_5',
    name:
        'لا إله إلا الله وحده لا شريك له له الملك وله الحمد وهو على كل شيء قدير',
    target: 100,
  ),
  Dhikr(id: 'preset_6', name: 'سبحان الله وبحمده', target: 100),
  Dhikr(
    id: 'preset_7',
    name: 'سبحان الله وبحمده سبحان الله العظيم',
    target: 100,
  ),
  Dhikr(id: 'preset_8', name: 'أستغفر الله', target: 100),
  Dhikr(id: 'preset_9', name: 'لا حول ولا قوة إلا بالله', target: 100),
  Dhikr(id: 'preset_10', name: 'اللهم صل وسلم على نبينا محمد', target: 100),
];

/// The virtue / reward of each preset dhikr, shown on the golden completion
/// card. Keyed by preset id. Custom adhkar have no entry and show only
/// "تقبل الله". Texts are quoted exactly as given.
const dhikrVirtues = <String, String>{
  'preset_1':
      '«أيعجز أحدكم أن يكسب كل يوم ألف حسنة؟ يسبح مئة تسبيحة، فيكتب له ألف حسنة، أو يحط عنه ألف خطيئة» (رواه مسلم)',
  'preset_2': '«والحمد لله تملأ الميزان» (رواه مسلم)',
  'preset_3':
      '«أحب الكلام إلى الله أربع: سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر» (رواه مسلم)',
  'preset_4': '«أفضل الذكر: لا إله إلا الله» (رواه الترمذي)',
  'preset_5':
      '«كانت له عدل عشر رقاب، وكتبت له مئة حسنة، ومحيت عنه مئة سيئة، وكانت له حرزًا من الشيطان» (متفق عليه)',
  'preset_6':
      '«من قال سبحان الله وبحمده في يوم مئة مرة حُطَّت خطاياه وإن كانت مثل زبد البحر» (متفق عليه)',
  'preset_7':
      '«كلمتان خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن: سبحان الله وبحمده، سبحان الله العظيم» (متفق عليه)',
  'preset_8':
      '«من لزم الاستغفار جعل الله له من كل ضيق مخرجًا، ومن كل هم فرجًا، ورزقه من حيث لا يحتسب» (رواه أبو داود)',
  'preset_9': '«لا حول ولا قوة إلا بالله كنز من كنوز الجنة» (متفق عليه)',
  'preset_10': '«من صلى عليَّ صلاة واحدة صلى الله عليه بها عشرًا» (رواه مسلم)',
};

String _todayString() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

/// On-device state (SharedPreferences, same keys as the Kotlin app).
/// No server, no network.
class TasbihStore extends ChangeNotifier {
  TasbihStore(this._prefs);

  final SharedPreferences _prefs;

  SunsetTheme theme = SunsetTheme.orange;
  int dailyTotal = 0;
  final Map<String, int> _presetCounts = {};
  List<Dhikr> customDhikrs = [];

  static Future<TasbihStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = TasbihStore(prefs);
    store._load();
    return store;
  }

  void _load() {
    final themeName = _prefs.getString('theme') ?? 'ORANGE';
    theme = switch (themeName) {
      'VIOLET' => SunsetTheme.violet,
      'NIGHT' => SunsetTheme.night,
      _ => SunsetTheme.orange,
    };
    for (final d in presetDhikrs) {
      _presetCounts[d.id] = _prefs.getInt('preset_count_${d.id}') ?? 0;
    }
    final raw = _prefs.getString('custom_dhikrs');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List;
        customDhikrs = list
            .map((e) => Dhikr.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        customDhikrs = [];
      }
    }
    // Daily total auto-resets each new day.
    final savedDate = _prefs.getString('daily_date') ?? '';
    dailyTotal =
        savedDate == _todayString() ? _prefs.getInt('daily_total') ?? 0 : 0;
    notifyListeners();
  }

  /// Re-check the day (called when the app resumes).
  void refreshDay() {
    final savedDate = _prefs.getString('daily_date') ?? '';
    if (savedDate != _todayString() && dailyTotal != 0) {
      dailyTotal = 0;
      notifyListeners();
    }
  }

  List<Dhikr> get allDhikrs => [
        for (final d in presetDhikrs)
          d.copyWith(count: _presetCounts[d.id] ?? 0),
        ...customDhikrs,
      ];

  ThemePalette get palette => palettes[theme]!;

  Future<void> setTheme(SunsetTheme t) async {
    theme = t;
    await _prefs.setString(
      'theme',
      switch (t) {
        SunsetTheme.orange => 'ORANGE',
        SunsetTheme.violet => 'VIOLET',
        SunsetTheme.night => 'NIGHT',
      },
    );
    notifyListeners();
  }

  /// Returns true if this tap completed the dhikr.
  bool increment(Dhikr d) {
    final next = d.count + 1;
    if (d.isPreset) {
      _presetCounts[d.id] = next;
      _prefs.setInt('preset_count_${d.id}', next);
    } else {
      customDhikrs = [
        for (final c in customDhikrs)
          c.id == d.id ? c.copyWith(count: next) : c,
      ];
      _saveCustom();
    }
    dailyTotal += 1;
    _prefs.setInt('daily_total', dailyTotal);
    _prefs.setString('daily_date', _todayString());
    notifyListeners();
    return next >= d.target;
  }

  Future<void> resetDhikr(Dhikr d) async {
    if (d.isPreset) {
      _presetCounts[d.id] = 0;
      await _prefs.setInt('preset_count_${d.id}', 0);
    } else {
      customDhikrs = [
        for (final c in customDhikrs)
          c.id == d.id ? c.copyWith(count: 0) : c,
      ];
      await _saveCustom();
    }
    notifyListeners();
  }

  Future<void> addCustom(String name, int target) async {
    final d = Dhikr(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      target: target,
      isPreset: false,
    );
    customDhikrs = [...customDhikrs, d];
    await _saveCustom();
    notifyListeners();
  }

  Future<void> updateCustom(String id, String name, int target) async {
    customDhikrs = [
      for (final c in customDhikrs)
        c.id == id ? c.copyWith(name: name, target: target) : c,
    ];
    await _saveCustom();
    notifyListeners();
  }

  Future<void> deleteCustom(String id) async {
    customDhikrs = [for (final c in customDhikrs) if (c.id != id) c];
    await _saveCustom();
    notifyListeners();
  }

  Future<void> _saveCustom() async {
    await _prefs.setString(
      'custom_dhikrs',
      jsonEncode(customDhikrs.map((d) => d.toJson()).toList()),
    );
  }
}
