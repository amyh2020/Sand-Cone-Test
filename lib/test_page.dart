part of 'main.dart';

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
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${t('avg')}: ${fmt(sm.avg, 2)} %', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${t('req')}: ${rep.f['req']}'),
                ]),
              ),
              const SizedBox(width: 8),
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
