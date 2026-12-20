import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const credit = 'تصميم : م / أحمد جمال  01029288681';

Widget creditBox(BuildContext c) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      color: Theme.of(c).colorScheme.primary,
      child: const Directionality(
        textDirection: TextDirection.rtl,
        child: Text(credit, textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );

// ───────────────────────── Localization ─────────────────────────
final lang = ValueNotifier<String>('ar');
bool get ar => lang.value == 'ar';
String t(String k) {
  final v = _s[k];
  if (v == null) return k;
  return ar ? v[1] : v[0];
}

const _s = <String, List<String>>{
  'app': ['Sand Cone Test', 'اختبار المخروط الرملي'],
  'title': ['FIELD DENSITY TEST SHEET — SAND CONE METHOD', 'نموذج اختبار الكثافة الحقلية — طريقة المخروط الرملي'],
  'std': ['Standard Reference: ASTM D1556 / AASHTO T191', 'المواصفة القياسية: ASTM D1556 / AASHTO T191'],
  'reports': ['Saved Reports', 'التقارير المحفوظة'],
  'newTest': ['New Test', 'اختبار جديد'],
  'empty': ['No reports yet.\nTap “New Test” to start.', 'لا توجد تقارير بعد.\nاضغط «اختبار جديد» للبدء.'],
  'search': ['Search…', 'بحث…'],
  'del': ['Delete', 'حذف'],
  'dup': ['Duplicate', 'نسخ'],
  'confirm': ['Delete this report?', 'حذف هذا التقرير؟'],
  'cancel': ['Cancel', 'إلغاء'],
  'ok': ['OK', 'موافق'],
  'save': ['Save', 'حفظ'],
  'pdf': ['PDF Report', 'تقرير PDF'],
  'share': ['Share PDF', 'مشاركة PDF'],
  'err': ['Error', 'خطأ'],
  'settings': ['Default Calibration', 'المعايرة الافتراضية'],
  'settingsHint': ['Applied to new tests', 'تُطبق على الاختبارات الجديدة'],
  'unnamed': ['(Unnamed project)', '(مشروع بدون اسم)'],
  's1': ['1. PROJECT & TEST INFORMATION', '1. بيانات المشروع والاختبار'],
  's2': ['2. CALIBRATION DATA (CONSTANT VALUES)', '2. بيانات المعايرة (قيم ثابتة)'],
  's3': ['3. FIELD & LABORATORY MEASUREMENTS (INPUT)', '3. القياسات الحقلية والمعملية (إدخال)'],
  's4': ['4. DENSITY & COMPACTION (AUTO-CALCULATED)', '4. حسابات الكثافة ونسبة الدمك (تلقائي)'],
  'project': ['Project Name', 'اسم المشروع'],
  'date': ['Date', 'التاريخ'],
  'location': ['Location / Station / Offset', 'الموقع / المحطة / الاتجاه'],
  'tester': ['Tested By', 'القائم بالاختبار'],
  'layer': ['Layer / Material Type', 'الطبقة / نوع المادة'],
  'proctor': ['Lab Proctor Ref. No.', 'رقم مرجع بروكتور المعملي'],
  'maxdd': ['Max. Dry Density γd,max (g/cm³)', 'أقصى كثافة جافة معملية γd,max (جم/سم³)'],
  'omc': ['Optimum Moisture, OMC (%)', 'محتوى الرطوبة الأمثل OMC (%)'],
  'req': ['Required Compaction (%)', 'نسبة الدمك المطلوبة (%)'],
  'notes': ['Specification / Notes', 'ملاحظات / المواصفة'],
  'gsand': ['Bulk Density of Calibration Sand γsand (g/cm³)', 'الكثافة الحجمية للرمل المعاير γsand (جم/سم³)'],
  'wcone': ['Mass of Sand to Fill Funnel + Base Plate Wcone (g)', 'وزن الرمل اللازم لملء القمع ولوح القاعدة Wcone (جم)'],
  'rem1': ['From sand calibration test', 'من تجربة معايرة الرمل'],
  'rem2': ['Cone & plate constant', 'ثابت القمع ولوح القاعدة'],
  'test': ['Test', 'نقطة'],
  'item': ['Item', 'البند'],
  'desc': ['Description', 'البيان'],
  'sym': ['Symbol', 'الرمز'],
  'unit': ['Unit', 'الوحدة'],
  'val': ['Value', 'القيمة'],
  'step': ['Step', 'م'],
  'formula': ['Formula', 'المعادلة'],
  'p_w1': ['Mass of Jar + Cone + Sand (Before Test)', 'وزن الإناء + القمع + الرمل (قبل الاختبار)'],
  'p_w2': ['Mass of Jar + Cone + Sand (After Test)', 'وزن الإناء + القمع + الرمل (بعد الاختبار)'],
  'p_w3': ['Mass of Wet Soil from Hole + Container', 'وزن التربة الرطبة من الحفرة + الوعاء'],
  'p_w4': ['Mass of Empty Container', 'وزن الوعاء فارغاً'],
  'p_can': ['Moisture Can No.', 'رقم علبة الرطوبة'],
  'p_m1': ['Mass of Can + Wet Soil', 'وزن العلبة + التربة الرطبة'],
  'p_m2': ['Mass of Can + Dry Soil', 'وزن العلبة + التربة الجافة'],
  'p_m3': ['Mass of Empty Moisture Can', 'وزن علبة الرطوبة فارغة'],
  'c9': ['Total Mass of Sand Used', 'إجمالي وزن الرمل المستخدم'],
  'c10': ['Mass of Sand in Hole', 'وزن الرمل داخل الحفرة'],
  'c11': ['Volume of Test Hole', 'حجم الحفرة'],
  'c12': ['Mass of Wet Soil from Hole', 'وزن التربة الرطبة من الحفرة'],
  'c13': ['Wet (Bulk) Density', 'الكثافة الرطبة الحقلية'],
  'c14': ['Mass of Water', 'وزن الماء'],
  'c15': ['Mass of Dry Soil', 'وزن التربة الجافة'],
  'c16': ['Field Moisture Content', 'محتوى الرطوبة الحقلي'],
  'c17': ['Field Dry Density', 'الكثافة الجافة الحقلية'],
  'c18': ['Degree of Compaction (RC)', 'درجة / نسبة الدمك (RC)'],
  'c19': ['Compaction Status', 'حالة القبول / الرفض'],
  'g': ['g', 'جم'],
  'gcm3': ['g/cm³', 'جم/سم³'],
  'cm3': ['cm³', 'سم³'],
  'pct': ['%', '%'],
  'dash': ['—', '—'],
  'pass': ['PASS', 'مقبول'],
  'fail': ['FAIL', 'مرفوض'],
  'avg': ['Average RC', 'متوسط نسبة الدمك'],
  'overall': ['Overall Result', 'النتيجة الإجمالية'],
  'none': ['—', '—'],
  'wn1': ['Test #: W2 is greater than W1', 'نقطة #: W2 أكبر من W1'],
  'wn2': ['Test #: M2 is greater than M1', 'نقطة #: M2 أكبر من M1'],
  'wn3': ['Test #: M3 is not less than M2', 'نقطة #: M3 ليست أقل من M2'],
  'wn4': ['Test #: sand in hole ≤ 0, check W1, W2, Wcone', 'نقطة #: وزن الرمل في الحفرة ≤ 0، راجع W1 و W2 و Wcone'],
  'wn5': ['Test #: RC is above 110%, check inputs', 'نقطة #: نسبة الدمك أعلى من 110%، راجع المدخلات'],
  'warn': ['Input Warnings', 'تنبيهات الإدخال'],
  'sig1': ['Tested By', 'القائم بالاختبار'],
  'sig2': ['Engineer / Reviewer', 'المهندس / المراجع'],
  'note': [
    'Note: Enter values in cream-shaded cells; results calculate automatically. Apply ASTM D4718 oversize correction if >5% retained on 19 mm (3/4 in.) sieve.',
    'ملاحظة: أدخل القيم في الخلايا ذات الخلفية الكريمية، وتظهر النتائج تلقائياً. يُطبق تصحيح الحصى الكبير (ASTM D4718) إذا زادت نسبة المحجوز على منخل 19 مم (3/4 بوصة) عن 5%.'
  ],
};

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

// ───────────────────────── App ─────────────────────────
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final p = await SharedPreferences.getInstance();
  lang.value = p.getString('lang') ?? (WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ar' ? 'ar' : 'en');
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: lang,
      builder: (_, l, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: t('app'),
        locale: Locale(l),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Tajawal',
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B5E3C)),
          appBarTheme: const AppBarTheme(centerTitle: true),
        ),
        home: Home(key: ValueKey(l)),
      ),
    );
  }
}

// ───────────────────────── Home ─────────────────────────
class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Rep> reps = [];
  String q = '';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final l = await Store.all();
    if (mounted) setState(() => reps = l);
  }

  Future<void> open(Rep r) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => TestPage(r)));
    load();
  }

  Future<void> create() async {
    final r = await Store.blank();
    await Store.save(r);
    await open(r);
  }

  Future<void> toggleLang() async {
    final p = await SharedPreferences.getInstance();
    final nl = ar ? 'en' : 'ar';
    await p.setString('lang', nl);
    lang.value = nl;
  }

  Future<void> settings() async {
    final d = await Store.defaults();
    final a = TextEditingController(text: d['gsand']);
    final b = TextEditingController(text: d['wcone']);
    final c = TextEditingController(text: d['req']);
    InputDecoration dec(String l) => InputDecoration(labelText: l, border: const OutlineInputBorder(), isDense: true);
    const kb = TextInputType.numberWithOptions(decimal: true);
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t('settings')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(t('settingsHint')),
            const SizedBox(height: 12),
            TextField(controller: a, keyboardType: kb, decoration: dec(t('gsand'))),
            const SizedBox(height: 10),
            TextField(controller: b, keyboardType: kb, decoration: dec(t('wcone'))),
            const SizedBox(height: 10),
            TextField(controller: c, keyboardType: kb, decoration: dec(t('req'))),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t('save'))),
        ],
      ),
    );
    if (ok == true) await Store.setDefaults({'gsand': a.text, 'wcone': b.text, 'req': c.text});
  }

  Future<void> remove(Rep r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(t('confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t('del'))),
        ],
      ),
    );
    if (ok == true) {
      await Store.remove(r.id);
      load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = reps.where((r) => q.isEmpty || '${r.f['project']} ${r.f['location']} ${r.f['layer']} ${r.f['date']}'.toLowerCase().contains(q.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(t('app')),
        actions: [
          IconButton(icon: const Icon(Icons.tune), tooltip: t('settings'), onPressed: settings),
          TextButton(onPressed: toggleLang, child: Text(ar ? 'EN' : 'عربي', style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
      bottomNavigationBar: SafeArea(child: creditBox(context)),
      floatingActionButton: FloatingActionButton.extended(onPressed: create, icon: const Icon(Icons.add), label: Text(t('newTest'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(hintText: t('search'), prefixIcon: const Icon(Icons.search), isDense: true, border: const OutlineInputBorder()),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(child: Text(t('empty'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 16)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final r = list[i];
                    final s = summarize(r);
                    final name = (r.f['project'] ?? '').isEmpty ? t('unnamed') : r.f['project']!;
                    return Card(
                      child: ListTile(
                        onTap: () => open(r),
                        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${r.f['date']}  •  ${r.f['location'] ?? ''}\n${t('avg')}: ${fmt(s.avg, 2)}%'),
                        isThreeLine: true,
                        leading: CircleAvatar(backgroundColor: statColor(s.overall), child: Icon(s.overall == null ? Icons.remove : (s.overall! ? Icons.check : Icons.close), color: Colors.white)),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) async {
                            if (v == 'd') {
                              await Store.save(r.copy());
                              load();
                            } else {
                              remove(r);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'd', child: Text(t('dup'))),
                            PopupMenuItem(value: 'x', child: Text(t('del'))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

// ───────────────────────── Test page ─────────────────────────
class TestPage extends StatefulWidget {
  final Rep rep;
  const TestPage(this.rep, {super.key});
  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  late final Rep rep = widget.rep;
  final ctl = <String, TextEditingController>{};
  Timer? _tm;

  String get(String k) {
    final p = k.split(':');
    return p[0] == 'h' ? (rep.f[p[1]] ?? '') : (rep.tests[int.parse(p[0].substring(1))][p[1]] ?? '');
  }

  void set(String k, String v) {
    final p = k.split(':');
    if (p[0] == 'h') {
      rep.f[p[1]] = v;
    } else {
      rep.tests[int.parse(p[0].substring(1))][p[1]] = v;
    }
  }

  TextEditingController c(String k) => ctl.putIfAbsent(k, () => TextEditingController(text: get(k)));

  void changed(String k, String v) {
    set(k, v);
    _tm?.cancel();
    _tm = Timer(const Duration(milliseconds: 300), () => Store.save(rep));
    setState(() {});
  }

  @override
  void dispose() {
    _tm?.cancel();
    Store.save(rep);
    for (final x in ctl.values) {
      x.dispose();
    }
    super.dispose();
  }

  static const cream = Color(0xFFFFF8E7);

  Widget tf(String k, String label, {bool num = false, int lines = 1, String? suffix}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: TextField(
          controller: c(k),
          keyboardType: num ? const TextInputType.numberWithOptions(decimal: true) : (lines > 1 ? TextInputType.multiline : TextInputType.text),
          maxLines: lines,
          onChanged: (v) => changed(k, v),
          decoration: InputDecoration(labelText: label, suffixText: suffix, isDense: true, border: const OutlineInputBorder(), filled: true, fillColor: cream),
        ),
      );

  Widget dateField() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: TextField(
          controller: c('h:date'),
          readOnly: true,
          onTap: () async {
            final init = DateTime.tryParse(get('h:date')) ?? DateTime.now();
            final d = await showDatePicker(context: context, initialDate: init, firstDate: DateTime(2000), lastDate: DateTime(2100));
            if (d != null) {
              c('h:date').text = d.toString().substring(0, 10);
              changed('h:date', c('h:date').text);
            }
          },
          decoration: InputDecoration(labelText: t('date'), isDense: true, border: const OutlineInputBorder(), filled: true, fillColor: cream, suffixIcon: const Icon(Icons.calendar_today, size: 18)),
        ),
      );

  Widget sec(String title, List<Widget> kids) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(color: Theme.of(context).colorScheme.primary, padding: const EdgeInsets.all(10), child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids)),
        ]),
      );

  List<String> warns() {
    final w = <String>[];
    for (var i = 0; i < 3; i++) {
      final x = rep.tests[i];
      final c = calc(rep, i);
      final w1 = n(x['w1']), w2 = n(x['w2']), m1 = n(x['m1']), m2 = n(x['m2']), m3 = n(x['m3']);
      final no = '${i + 1}';
      if (w1 != null && w2 != null && w2 > w1) w.add(t('wn1').replaceAll('#', no));
      if (m1 != null && m2 != null && m2 > m1) w.add(t('wn2').replaceAll('#', no));
      if (m2 != null && m3 != null && m3 >= m2) w.add(t('wn3').replaceAll('#', no));
      if (c.whole != null && c.whole! <= 0) w.add(t('wn4').replaceAll('#', no));
      if (c.rc != null && c.rc! > 110) w.add(t('wn5').replaceAll('#', no));
    }
    return w;
  }

  Future<void> exportPdf(bool share) async {
    try {
      final b = await buildPdf(rep);
      final name = 'SandCone_${rep.f['date']}.pdf';
      if (share) {
        await Printing.sharePdf(bytes: b, filename: name);
      } else {
        await Printing.layoutPdf(onLayout: (_) async => b, name: name);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${t('err')}: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = [for (var i = 0; i < 3; i++) calc(rep, i)];
    final sm = summarize(rep);
    final ws = warns();
    final name = (rep.f['project'] ?? '').isEmpty ? t('unnamed') : rep.f['project']!;
    return Scaffold(
      appBar: AppBar(
        title: Text(name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(icon: const Icon(Icons.picture_as_pdf), tooltip: t('pdf'), onPressed: () => exportPdf(false)),
          IconButton(icon: const Icon(Icons.share), tooltip: t('share'), onPressed: () => exportPdf(true)),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        sec(t('s1'), [
          tf('h:project', t('project')),
          dateField(),
          tf('h:location', t('location')),
          tf('h:tester', t('tester')),
          tf('h:layer', t('layer')),
          tf('h:proctor', t('proctor')),
          tf('h:maxdd', t('maxdd'), num: true),
          tf('h:omc', t('omc'), num: true),
          tf('h:req', t('req'), num: true),
          tf('h:notes', t('notes'), lines: 2),
        ]),
        sec(t('s2'), [
          tf('h:gsand', t('gsand'), num: true),
          tf('h:wcone', t('wcone'), num: true),
        ]),
        sec(t('s3'), [
          for (final p in params) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('${t('p_${p[0]}')}  (${p[1]}${p[2] == 'dash' ? '' : ' - ${t(p[2])}'})', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Row(children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: tf('t$i:${p[0]}', '${t('test')} ${i + 1}', num: p[0] != 'can')),
              ]
            ]),
          ]
        ]),
        sec(t('s4'), [
          if (ws.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.orange.shade50, border: Border.all(color: Colors.orange), borderRadius: BorderRadius.circular(6)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('⚠ ${t('warn')}', style: const TextStyle(fontWeight: FontWeight.bold)),
                for (final x in ws) Text('• $x'),
              ]),
            ),
          Table(
            columnWidths: const {0: FlexColumnWidth(3.4), 1: FlexColumnWidth(1.6), 2: FlexColumnWidth(1.6), 3: FlexColumnWidth(1.6)},
            border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade300)),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(decoration: BoxDecoration(color: Colors.brown.shade50), children: [
                cell('${t('step')} / ${t('desc')}', bold: true),
                for (var i = 0; i < 3; i++) cell('${t('test')} ${i + 1}', bold: true, center: true),
              ]),
              for (final r in calcRows)
                TableRow(
                  decoration: r.no == 18 ? BoxDecoration(color: Colors.amber.shade50) : null,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${r.no}. ${t(r.key)}  (${t(r.unit)})', style: TextStyle(fontSize: 12.5, fontWeight: r.no == 18 ? FontWeight.bold : FontWeight.normal)),
                        Directionality(textDirection: TextDirection.ltr, child: Text(r.formula, style: const TextStyle(fontSize: 10.5, color: Colors.grey))),
                      ]),
                    ),
                    for (var i = 0; i < 3; i++) cell(fmt(r.fn(cs[i]), r.dec), center: true, bold: r.no == 18),
                  ],
                ),
              TableRow(children: [
                cell('19. ${t('c19')}', bold: true),
                for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.all(4), child: chip(cs[i].pass)),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: statColor(sm.overall).withOpacity(.12), border: Border.all(color: statColor(sm.overall)), borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t('avg')}: ${fmt(sm.avg, 2)} %', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${t('req')}: ${rep.f['req']}'),
              ]),
              Column(children: [Text(t('overall')), chip(sm.overall)]),
            ]),
          ),
        ]),
        Padding(padding: const EdgeInsets.all(8), child: Text(t('note'), style: const TextStyle(fontSize: 12, color: Colors.grey))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => exportPdf(false), icon: const Icon(Icons.picture_as_pdf), label: Text(t('pdf')))),
          const SizedBox(width: 8),
          Expanded(child: FilledButton.icon(onPressed: () => exportPdf(true), icon: const Icon(Icons.share), label: Text(t('share')))),
        ]),
        const SizedBox(height: 12),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: creditBox(context)),
        const SizedBox(height: 30),
      ]),
    );
  }

  Widget cell(String s, {bool bold = false, bool center = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Text(s, textAlign: center ? TextAlign.center : TextAlign.start, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      );

  Widget chip(bool? p) => Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: statColor(p), borderRadius: BorderRadius.circular(6)),
        child: Text(stat(p), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      );
}

// ───────────────────────── PDF ─────────────────────────
Future<Uint8List> buildPdf(Rep r) async {
  final reg = pw.Font.ttf(await rootBundle.load('assets/fonts/Tajawal-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Tajawal-Bold.ttf'));
  final dir = ar ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  final al = ar ? pw.TextAlign.right : pw.TextAlign.left;
  final cs = [for (var i = 0; i < 3; i++) calc(r, i)];
  final sm = summarize(r);
  final brown = PdfColor.fromHex('#8B5E3C');
  PdfColor pc(bool? p) => p == null ? PdfColors.grey700 : (p ? PdfColor.fromHex('#2E7D32') : PdfColor.fromHex('#C62828'));

  pw.Widget d(pw.Widget w) => pw.Directionality(textDirection: dir, child: w);

  pw.Widget cell(String s, {bool b = false, bool center = false, PdfColor? bg, PdfColor? color, double fs = 8.5}) => pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 3),
        decoration: pw.BoxDecoration(color: bg, border: pw.Border.all(width: .4, color: PdfColors.grey700)),
        alignment: center ? pw.Alignment.center : (ar ? pw.Alignment.centerRight : pw.Alignment.centerLeft),
        child: pw.Text(s, textDirection: dir, textAlign: center ? pw.TextAlign.center : al, style: pw.TextStyle(font: b ? bold : reg, fontSize: fs, color: color)),
      );

  pw.Widget row(List<String> v, List<int> fl, {bool b = false, PdfColor? bg, List<bool>? ctr, PdfColor? color}) => d(pw.Row(
        textDirection: dir,
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [for (var i = 0; i < v.length; i++) pw.Expanded(flex: fl[i], child: cell(v[i], b: b, bg: bg, color: color, center: ctr != null && ctr[i]))],
      ));

  pw.Widget head(String s) => d(pw.Container(
        margin: const pw.EdgeInsets.only(top: 8),
        color: brown,
        padding: const pw.EdgeInsets.all(4),
        alignment: ar ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        child: pw.Text(s, textDirection: dir, style: pw.TextStyle(font: bold, fontSize: 9.5, color: PdfColors.white)),
      ));

  String v(String k) => r.f[k] ?? '';
  final shade = PdfColor.fromHex('#F3E9DC');
  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(24),
    theme: pw.ThemeData.withFont(base: reg, bold: bold),
    build: (_) => [
      d(pw.Center(child: pw.Text(t('title'), textDirection: dir, style: pw.TextStyle(font: bold, fontSize: 13)))),
      d(pw.Center(child: pw.Text(t('std'), textDirection: dir, style: const pw.TextStyle(fontSize: 9)))),
      head(t('s1')),
      row([t('project'), v('project'), t('date'), v('date')], [3, 4, 3, 3], ctr: [false, false, false, false]),
      row([t('location'), v('location'), t('tester'), v('tester')], [3, 4, 3, 3]),
      row([t('layer'), v('layer'), t('proctor'), v('proctor')], [3, 4, 3, 3]),
      row([t('maxdd'), v('maxdd'), t('omc'), v('omc')], [3, 4, 3, 3]),
      row([t('req'), v('req'), t('notes'), v('notes')], [3, 4, 3, 3]),
      head(t('s2')),
      row([t('item'), t('desc'), t('sym'), t('unit'), t('val'), t('notes')], [1, 6, 2, 2, 2, 4], b: true, bg: shade),
      row([ar ? 'أ' : 'A', t('gsand').split(' γ')[0], 'γsand', t('gcm3'), v('gsand'), t('rem1')], [1, 6, 2, 2, 2, 4]),
      row([ar ? 'ب' : 'B', t('wcone').split(' Wcone')[0], 'Wcone', t('g'), v('wcone'), t('rem2')], [1, 6, 2, 2, 2, 4]),
      head(t('s3')),
      row([t('step'), t('desc'), t('sym'), t('unit'), '${t('test')} 1', '${t('test')} 2', '${t('test')} 3'], [1, 6, 2, 2, 2, 2, 2], b: true, bg: shade),
      for (var k = 0; k < params.length; k++)
        row(
          ['${k + 1}', t('p_${params[k][0]}'), params[k][1], t(params[k][2]), for (var i = 0; i < 3; i++) r.tests[i][params[k][0]] ?? ''],
          [1, 6, 2, 2, 2, 2, 2],
          ctr: [true, false, true, true, true, true, true],
        ),
      head(t('s4')),
      row([t('step'), t('desc'), t('formula'), t('unit'), '${t('test')} 1', '${t('test')} 2', '${t('test')} 3'], [1, 5, 5, 2, 2, 2, 2], b: true, bg: shade),
      for (final x in calcRows)
        row(
          ['${x.no}', t(x.key), x.formula, t(x.unit), for (var i = 0; i < 3; i++) fmt(x.fn(cs[i]), x.dec)],
          [1, 5, 5, 2, 2, 2, 2],
          b: x.no == 18,
          bg: x.no == 18 ? PdfColor.fromHex('#FFF3C4') : null,
          ctr: [true, false, false, true, true, true, true],
        ),
      d(pw.Row(textDirection: dir, crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Expanded(flex: 1, child: cell('19', center: true)),
        pw.Expanded(flex: 5, child: cell(t('c19'), b: true)),
        pw.Expanded(flex: 5, child: cell('RC ≥ ${v('req')} %')),
        pw.Expanded(flex: 2, child: cell(t('dash'), center: true)),
        for (var i = 0; i < 3; i++) pw.Expanded(flex: 2, child: cell(stat(cs[i].pass), b: true, center: true, bg: pc(cs[i].pass), color: PdfColors.white)),
      ])),
      pw.SizedBox(height: 8),
      row([t('avg'), '${fmt(sm.avg, 2)} %', t('overall'), stat(sm.overall)], [4, 3, 4, 3], b: true, bg: shade),
      pw.SizedBox(height: 28),
      d(pw.Row(textDirection: dir, mainAxisAlignment: pw.MainAxisAlignment.spaceAround, children: [
        pw.Column(children: [pw.Text(t('sig1'), textDirection: dir, style: pw.TextStyle(font: bold, fontSize: 9)), pw.SizedBox(height: 22), pw.Container(width: 130, height: .6, color: PdfColors.black)]),
        pw.Column(children: [pw.Text(t('sig2'), textDirection: dir, style: pw.TextStyle(font: bold, fontSize: 9)), pw.SizedBox(height: 22), pw.Container(width: 130, height: .6, color: PdfColors.black)]),
      ])),
      pw.SizedBox(height: 10),
      pw.Directionality(
        textDirection: pw.TextDirection.rtl,
        child: pw.Container(
          width: double.infinity,
          color: brown,
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(credit, textDirection: pw.TextDirection.rtl, textAlign: pw.TextAlign.center, style: pw.TextStyle(font: bold, fontSize: 16, color: PdfColors.white)),
        ),
      ),
      pw.SizedBox(height: 8),
      d(pw.Text(t('note'), textDirection: dir, textAlign: al, style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700))),
    ],
  ));
  return doc.save();
}
