import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/subscription_plans_repo.dart';
import 'subscription_plan_edit_page.dart';

class SubscriptionPlansPage extends StatefulWidget {
  const SubscriptionPlansPage({super.key});
  @override
  State<SubscriptionPlansPage> createState() => _SubscriptionPlansPageState();
}

class _SubscriptionPlansPageState extends State<SubscriptionPlansPage> {
  final _repo = SubscriptionPlansRepo();
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];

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
      final data = await _repo.listAdmin();
      if (!mounted) return;
      setState(() => _rows = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([Map<String, dynamic>? plan]) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => SubscriptionPlanEditPage(plan: plan)),
    );
    if (ok == true && mounted) _load();
  }

  Future<void> _disablePlan(String id) async {
    await _repo.disable(id);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Packs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: Text(S.t('create')),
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
            ElevatedButton(onPressed: _load, child: Text(S.t('retry'))),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: _rows.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final p = _rows[i];
            final id = (p['id'] ?? '').toString();
            final name = (p['name'] ?? '').toString();
            final type = (p['type'] ?? 'both').toString();
            final months = (p['durationMonths'] ?? 0).toString();
            final priceCents = (p['priceCents'] ?? 0) as int;
            final currency = (p['currency'] ?? '').toString();
            final active = (p['isActive'] ?? true) == true;

            return Card(
              child: ListTile(
                title: Text(name),
                subtitle: Text('$type • $months months • ${(priceCents / 100).toStringAsFixed(2)} $currency'
                    '${active ? '' : ' • disabled'}'),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') _openEditor(p);
                    if (v == 'disable') await _disablePlan(id);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'disable', child: Text('Disable')),
                  ],
                ),
                onTap: () => _openEditor(p),
              ),
            );
          },
        ),
      ),
    );
  }
}
