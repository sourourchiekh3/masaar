import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/meals_repo.dart';
import 'meal_edit_page.dart';

class MealsListPage extends StatefulWidget {
  const MealsListPage({super.key});
  @override
  State<MealsListPage> createState() => _MealsListPageState();
}

class _MealsListPageState extends State<MealsListPage> {
  final _repo = MealsRepo();
  final _q = TextEditingController();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    _rows = await _repo.list(q: _q.text);
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.t('meals'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MealEditPage()));
          if (saved == true) _load();
        },
        icon: const Icon(Icons.add), label: Text(S.t('add_meal')),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _q,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: S.t('search')),
            onSubmitted: (_) => _load(),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
            onRefresh: _load,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16,0,16,16),
              itemCount: _rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final m = _rows[i];
                return Card(
                  child: ListTile(
                    leading: m['image_url'] != null ? CircleAvatar(backgroundImage: NetworkImage(m['image_url'])) : const CircleAvatar(child: Icon(Icons.restaurant)),
                    title: Text(m['title'] ?? ''),
                    subtitle: Text('${m['calories'] ?? 0} ${S.t('calories')}'),
                    onTap: () async {
                      final saved = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => MealEditPage(row: m)));
                      if (saved == true) _load();
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async { await _repo.delete(m['id']); _load(); },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}
