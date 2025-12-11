import 'package:flutter/material.dart';
import '../core/lang.dart';
import '../data/supa.dart';

class CatalogItemPicker extends StatefulWidget {
  final String initialTab; // 'meal' or 'workout'
  const CatalogItemPicker({super.key, this.initialTab = 'meal'});

  @override
  State<CatalogItemPicker> createState() => _CatalogItemPickerState();
}

class _CatalogItemPickerState extends State<CatalogItemPicker>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _q = TextEditingController();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab == 'workout' ? 1 : 0,
    )..addListener(_load);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final isMeals = _tab.index == 0;
    final path = isMeals ? '/admin/meals' : '/admin/workouts';
    final query = <String, dynamic>{};
    if (_q.text.trim().isNotEmpty) {
      query['q'] = _q.text.trim();
    }
    final json =
    await api.get(path, query: query) as Map<String, dynamic>;
    final data = json['data'] as List<dynamic>;
    setState(() {
      _rows = data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [Text(S.t('meal')), Text(S.t('workout'))];
    return Dialog(
      child: SizedBox(
        width: 420,
        height: 520,
        child: Column(
          children: [
            TabBar(controller: _tab, tabs: tabs),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _q,
                decoration: InputDecoration(
                  hintText: S.t('search'),
                  prefixIcon: const Icon(Icons.search),
                ),
                onSubmitted: (_) => _load(),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                itemCount: _rows.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final r = _rows[i];
                  final title = r['title'] ?? '';
                  final sub = _tab.index == 1 ? (r['level'] ?? '') : '';
                  return ListTile(
                    title: Text(title),
                    subtitle:
                    sub.isEmpty ? null : Text(sub.toString()),
                    onTap: () {
                      Navigator.of(context).pop({
                        'type': _tab.index == 0 ? 'meal' : 'workout',
                        'id': r['id'] as int,
                        'title': title,
                      });
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
