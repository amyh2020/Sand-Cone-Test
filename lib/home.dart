part of 'main.dart';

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
