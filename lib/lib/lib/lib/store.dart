part of 'main.dart';

// ───────────────────────── Storage ─────────────────────────
class Store {
  static Future<SharedPreferences> get _p => SharedPreferences.getInstance();
  static Future<List<Rep>> all() async {
    final p = await _p;
    return (p.getStringList('reports') ?? []).map((e) => Rep.fromJson(jsonDecode(e) as Map<String, dynamic>)).toList();
  }

  static Future<void> save(Rep r) async {
    final p = await _p;
    final l = await all();
    final i = l.indexWhere((e) => e.id == r.id);
    if (i >= 0) {
      l[i] = r;
    } else {
      l.insert(0, r);
    }
    await p.setStringList('reports', l.map((e) => jsonEncode(e.toJson())).toList());
  }

  static Future<void> remove(String id) async {
    final p = await _p;
    final l = await all();
    l.removeWhere((e) => e.id == id);
    await p.setStringList('reports', l.map((e) => jsonEncode(e.toJson())).toList());
  }

  static Future<Map<String, String>> defaults() async {
    final p = await _p;
    return {
      'gsand': p.getString('d_gsand') ?? '',
      'wcone': p.getString('d_wcone') ?? '',
      'req': p.getString('d_req') ?? '95',
    };
  }

  static Future<void> setDefaults(Map<String, String> d) async {
    final p = await _p;
    for (final e in d.entries) {
      await p.setString('d_${e.key}', e.value);
    }
  }

  static Future<Rep> blank() async {
    final d = await defaults();
    final f = {for (final k in hKeys) k: ''};
    f['date'] = DateTime.now().toString().substring(0, 10);
    f['req'] = d['req']!;
    f['gsand'] = d['gsand']!;
    f['wcone'] = d['wcone']!;
    return Rep(DateTime.now().microsecondsSinceEpoch.toString(), f, [for (var i = 0; i < 3; i++) {for (final k in tKeys) k: ''}]);
  }
}
