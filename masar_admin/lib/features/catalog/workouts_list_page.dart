import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/workouts_repo.dart';
import 'workout_edit_page.dart';

class WorkoutsListPage extends StatefulWidget {
  const WorkoutsListPage({super.key});
  @override
  State<WorkoutsListPage> createState() => _WorkoutsListPageState();
}

class _WorkoutsListPageState extends State<WorkoutsListPage> {
  final _repo = WorkoutsRepo();
  final _q = TextEditingController();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _rows = await _repo.list(q: _q.text);
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.t('workouts'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const WorkoutEditPage()),
          );
          if (saved == true) _load();
        },
        icon: const Icon(Icons.add),
        label: Text(S.t('add_workout')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _q,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: S.t('search'),
              ),
              onSubmitted: (_) => _load(),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: _rows.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final w = _rows[i];
                  final duration = (w['duration_min'] ?? 0) as int;
                  final levelKey = (w['level'] ?? '') as String;
                  final levelLabel = levelKey.isNotEmpty
                      ? S.t(levelKey) // ex: beginner → "Beginner" / "مبتدئ"
                      : '';

                  final subtitleText = levelLabel.isNotEmpty
                      ? '$duration ${S.t('min_unit')} • $levelLabel'
                      : '$duration ${S.t('min_unit')}';

                  return Card(
                    child: ListTile(
                      leading: w['image_url'] != null
                          ? CircleAvatar(
                        backgroundImage:
                        NetworkImage(w['image_url']),
                      )
                          : const CircleAvatar(
                        child: Icon(Icons.fitness_center),
                      ),
                      title: Text(w['title'] ?? ''),
                      subtitle: Text(subtitleText),
                      onTap: () async {
                        final saved = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                WorkoutEditPage(row: w),
                          ),
                        );
                        if (saved == true) _load();
                      },
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          await _repo.delete(w['id']);
                          _load();
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
