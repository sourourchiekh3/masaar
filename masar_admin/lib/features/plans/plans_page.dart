import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/plans_repo.dart';
import 'plan_edit_page.dart';

class PlansPage extends StatefulWidget {
  const PlansPage({super.key});
  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  final _repo = PlansRepo();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _repo.list();
      if (!mounted) return;
      setState(() => _rows = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('something_went_wrong'))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([Map<String, dynamic>? plan]) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PlanEditPage(plan: plan)),
    );
    if (ok == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.t('plans'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: Text(S.t('new_plan')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _load,
              child: Text(S.t('retry')),
            ),
          ],
        ),
      )
          : _rows.isEmpty
          ? Center(child: Text(S.t('no_plans')))
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: _rows.length,
          separatorBuilder: (_, __) =>
          const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final p = _rows[i];
            final title = (p['title'] as String?) ?? '';
            final goalRaw = (p['goal'] as String?) ?? '';
            final days = (p['days'] as int?) ?? 0;

            // On essaie de traduire la valeur du goal si on la connaît
            final goalLabel = goalRaw.isEmpty
                ? '-'
                : S.t(goalRaw); // ex: 'lose_weight' -> 'Lose weight' / 'تنحيف'

            return Card(
              child: ListTile(
                title: Text(title),
                subtitle: Text(
                  '${S.t('goal')}: $goalLabel • ${S.t('days')}: $days',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openEditor(p),
              ),
            );
          },
        ),
      ),
    );
  }
}
