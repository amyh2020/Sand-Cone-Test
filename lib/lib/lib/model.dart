part of 'main.dart';

// ───────────────────────── Model & calc ─────────────────────────
double? n(String? s) {
  if (s == null) return null;
  var x = s.trim();
  if (x.isEmpty) return null;
  const a = '٠١٢٣٤٥٦٧٨٩';
  for (var i = 0; i < 10; i++) {
    x = x.replaceAll(a[i], '$i');
  }
  x = x.replaceAll('٫', '.').replaceAll(',', '.');
  return double.tryParse(x);
}

const hKeys = ['project', 'date', 'location', 'tester', 'layer', 'proctor', 'maxdd', 'omc', 'req', 'notes', 'gsand', 'wcone'];
const tKeys = ['w1', 'w2', 'w3', 'w4', 'can', 'm1', 'm2', 'm3'];

class Rep {
  String id;
  Map<String, String> f;
  List<Map<String, String>> tests;
  Rep(this.id, this.f, this.tests);
  Map<String, dynamic> toJson() => {'id': id, 'f': f, 'tests': tests};
  factory Rep.fromJson(Map<String, dynamic> j) => Rep(
        j['id'] as String,
        Map<String, String>.from(j['f'] as Map),
        (j['tests'] as List).map((e) => Map<String, String>.from(e as Map)).toList(),
      );
  Rep copy() => Rep(DateTime.now().microsecondsSinceEpoch.toString(), Map.of(f), [for (final x in tests) Map.of(x)]);
}

class Calc {
  double? wused, whole, v, wwet, gwet, ww, ws, w, gd, rc;
  bool? pass;
}

Calc calc(Rep r, int i) {
  final x = r.tests[i];
  final gs = n(r.f['gsand']), wc = n(r.f['wcone']), md = n(r.f['maxdd']), rq = n(r.f['req']);
  final w1 = n(x['w1']), w2 = n(x['w2']), w3 = n(x['w3']), w4 = n(x['w4']);
  final m1 = n(x['m1']), m2 = n(x['m2']), m3 = n(x['m3']);
  final c = Calc();
  if (w1 != null && w2 != null) c.wused = w1 - w2;
  final wu = c.wused;
  if (wu != null && wc != null) c.whole = wu - wc;
  final wh = c.whole;
  if (wh != null && gs != null && gs != 0) c.v = wh / gs;
  if (w3 != null && w4 != null) c.wwet = w3 - w4;
  if (c.wwet != null && c.v != null && c.v != 0) c.gwet = c.wwet! / c.v!;
  if (m1 != null && m2 != null) c.ww = m1 - m2;
  if (m2 != null && m3 != null) c.ws = m2 - m3;
  if (c.ww != null && c.ws != null && c.ws != 0) c.w = c.ww! / c.ws! * 100;
  if (c.gwet != null && c.w != null) c.gd = c.gwet! / (1 + c.w! / 100);
  if (c.gd != null && md != null && md != 0) c.rc = c.gd! / md * 100;
  if (c.rc != null && rq != null) c.pass = c.rc! >= rq;
  return c;
}

class Sum {
  double? avg;
  int ok = 0, bad = 0;
  bool? get overall => bad > 0 ? false : (ok > 0 ? true : null);
}

Sum summarize(Rep r) {
  final s = Sum();
  double tot = 0;
  int k = 0;
  for (var i = 0; i < 3; i++) {
    final c = calc(r, i);
    if (c.rc != null) {
      tot += c.rc!;
      k++;
    }
    if (c.pass == true) s.ok++;
    if (c.pass == false) s.bad++;
  }
  if (k > 0) s.avg = tot / k;
  return s;
}

String fmt(double? v, int d) => v == null ? '—' : v.toStringAsFixed(d);
String stat(bool? p) => p == null ? '—' : (p ? t('pass') : t('fail'));
Color statColor(bool? p) => p == null ? Colors.grey : (p ? const Color(0xFF2E7D32) : const Color(0xFFC62828));

class R {
  final int no;
  final String key, formula, unit;
  final double? Function(Calc) fn;
  final int dec;
  const R(this.no, this.key, this.formula, this.unit, this.fn, this.dec);
}

final calcRows = <R>[
  R(9, 'c9', 'Wused = W1 - W2', 'g', (c) => c.wused, 1),
  R(10, 'c10', 'Whole = Wused - Wcone', 'g', (c) => c.whole, 1),
  R(11, 'c11', 'V = Whole / γsand', 'cm3', (c) => c.v, 1),
  R(12, 'c12', 'Wwet = W3 - W4', 'g', (c) => c.wwet, 1),
  R(13, 'c13', 'γwet = Wwet / V', 'gcm3', (c) => c.gwet, 3),
  R(14, 'c14', 'Ww = M1 - M2', 'g', (c) => c.ww, 1),
  R(15, 'c15', 'Ws = M2 - M3', 'g', (c) => c.ws, 1),
  R(16, 'c16', 'w = (Ww / Ws) × 100', 'pct', (c) => c.w, 2),
  R(17, 'c17', 'γd = γwet / (1 + w/100)', 'gcm3', (c) => c.gd, 3),
  R(18, 'c18', 'RC = (γd / γd,max) × 100', 'pct', (c) => c.rc, 2),
];

const params = [
  ['w1', 'W1', 'g'],
  ['w2', 'W2', 'g'],
  ['w3', 'W3', 'g'],
  ['w4', 'W4', 'g'],
  ['can', 'Can #', 'dash'],
  ['m1', 'M1', 'g'],
  ['m2', 'M2', 'g'],
  ['m3', 'M3', 'g'],
];
