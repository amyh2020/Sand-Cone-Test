part of 'main.dart';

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
