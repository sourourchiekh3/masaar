import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/plans_repo.dart';
import '../../widgets/catalog_item_picker.dart';

class PlanEditPage extends StatefulWidget {
  final Map<String, dynamic>? plan;
  const PlanEditPage({super.key, this.plan});
  @override
  State<PlanEditPage> createState() => _PlanEditPageState();
}

class _PlanEditPageState extends State<PlanEditPage>
    with TickerProviderStateMixin {
  final _repo = PlansRepo();
  final _title = TextEditingController();
  String _goal = 'lose_weight';
  final _daysCtrl = TextEditingController(text: '7');
  int _planId = 0;

  late TabController _tabs;
  final Map<int, List<Map<String, dynamic>>> _cache = {}; // day -> items
  bool _busy = false;

  void _onTabChanged() {
    if (!_tabs.indexIsChanging) {
      _loadDay(_tabs.index);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.plan != null) {
      _planId = widget.plan!['id'] as int;
      _title.text = widget.plan!['title'] ?? '';
      _goal = widget.plan!['goal'] ?? 'lose_weight';
      _daysCtrl.text = (widget.plan!['days'] ?? 7).toString();
    }
    final initLen = int.tryParse(_daysCtrl.text) ?? 7;
    _tabs = TabController(length: initLen, vsync: this)
      ..addListener(_onTabChanged);

    if (_planId != 0 && initLen > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDay(0));
    }
  }

  Future<void> _saveMeta() async {
    setState(() => _busy = true);
    try {
      final map = {
        if (_planId != 0) 'id': _planId,
        'title': _title.text.trim(),
        'goal': _goal,
        'days': int.tryParse(_daysCtrl.text) ?? 7,
      };
      final saved = await _repo.upsertPlan(map);
      _planId = saved['id'] as int;

      final d = (saved['days'] as int?) ?? 0;
      if (d != _tabs.length) {
        _tabs.removeListener(_onTabChanged);
        _tabs.dispose();
        _tabs = TabController(length: d, vsync: this)
          ..addListener(_onTabChanged);
        if (mounted) setState(() {});
        if (_planId != 0 && d > 0) _loadDay(0);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.t('save'))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadDay(int dayIndex) async {
    if (!mounted || _planId == 0) return;
    try {
      final rows = await _repo.dayItems(_planId, dayIndex);
      final mealIds = rows
          .where((e) => e['type'] == 'meal')
          .map<int>((e) => e['ref_id'] as int)
          .toList();
      final workoutIds = rows
          .where((e) => e['type'] == 'workout')
          .map<int>((e) => e['ref_id'] as int)
          .toList();
      final titles = <int, String>{};
      titles.addAll(await _repo.mealTitles(mealIds));
      titles.addAll(await _repo.workoutTitles(workoutIds));
      for (final r in rows) {
        r['display'] =
            titles[r['ref_id']] ?? '${r['type']}#${r['ref_id']}';
      }
      if (mounted) setState(() => _cache[dayIndex] = rows);
    } catch (_) {
      // optionnel: afficher un snackbar d'erreur
    }
  }

  Future<void> _addItem(int dayIndex) async {
    if (_planId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('save_plan_first'))),
      );
      return;
    }
    final picked = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const CatalogItemPicker(),
    );
    if (picked == null) return;
    final list = _cache[dayIndex] ?? [];
    await _repo.addItem(
      planId: _planId,
      dayIndex: dayIndex,
      type: picked['type'] as String,
      refId: picked['id'] as int,
      orderIndex: list.length,
    );
    await _loadDay(dayIndex);
  }

  Future<void> _deleteItem(int dayIndex, int itemId) async {
    await _repo.deleteItem(itemId);
    await _loadDay(dayIndex);
  }

  Future<void> _reorder(int dayIndex, int oldIndex, int newIndex) async {
    final list =
    List<Map<String, dynamic>>.from(_cache[dayIndex] ?? []);
    if (newIndex > oldIndex) newIndex -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    setState(() => _cache[dayIndex] = list);
    await _repo.reorderDay(
      _planId,
      dayIndex,
      list.map<int>((e) => e['id'] as int).toList(),
    );
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    _title.dispose();
    _daysCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = _tabs.length;

    final header = Padding(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, c) {
          final narrow = c.maxWidth < 640;
          final fields = [
            if (narrow) ...[
              TextField(
                controller: _title,
                decoration: InputDecoration(
                  labelText: S.t('title'),
                  isDense: true,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 8),
            ] else
              Expanded(
                child: TextField(
                  controller: _title,
                  decoration: InputDecoration(
                    labelText: S.t('title'),
                    isDense: true,
                  ),
                  textInputAction: TextInputAction.next,
                ),
              ),
            if (!narrow) const SizedBox(width: 8),
            if (narrow)
              DropdownButtonFormField<String>(
                value: _goal,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                      value: 'lose_weight',
                      child: Text(S.t('lose_weight'))),
                  DropdownMenuItem(
                      value: 'build_muscle',
                      child: Text(S.t('build_muscle'))),
                  DropdownMenuItem(
                      value: 'tone_up', child: Text(S.t('tone_up'))),
                  DropdownMenuItem(
                      value: 'stay_fit', child: Text(S.t('stay_fit'))),
                ],
                onChanged: (v) =>
                    setState(() => _goal = v ?? 'lose_weight'),
                decoration: InputDecoration(
                  labelText: S.t('goal'),
                  isDense: true,
                ),
              )
            else
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _goal,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem(
                        value: 'lose_weight',
                        child: Text(S.t('lose_weight'))),
                    DropdownMenuItem(
                        value: 'build_muscle',
                        child: Text(S.t('build_muscle'))),
                    DropdownMenuItem(
                        value: 'tone_up',
                        child: Text(S.t('tone_up'))),
                    DropdownMenuItem(
                        value: 'stay_fit',
                        child: Text(S.t('stay_fit'))),
                  ],
                  onChanged: (v) =>
                      setState(() => _goal = v ?? 'lose_weight'),
                  decoration: InputDecoration(
                    labelText: S.t('goal'),
                    isDense: true,
                  ),
                ),
              ),
            if (!narrow) const SizedBox(width: 8),
            ConstrainedBox(
              constraints: narrow
                  ? const BoxConstraints(minWidth: 100)
                  : const BoxConstraints(
                minWidth: 100,
                maxWidth: 140,
              ),
              child: TextField(
                controller: _daysCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: S.t('days'),
                  isDense: true,
                ),
                onSubmitted: (_) => _saveMeta(),
              ),
            ),
            SizedBox(
              width: narrow ? 0 : 8,
              height: narrow ? 8 : 0,
            ),
            FilledButton(
              onPressed: _busy ? null : _saveMeta,
              child: Text(
                  _planId == 0 ? S.t('create') : S.t('save')),
            ),
          ];

          return narrow
              ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: fields,
          )
              : Row(children: fields);
        },
      ),
    );

    final tabs = days > 0
        ? TabBar(
      controller: _tabs,
      isScrollable: true,
      tabs: List.generate(
        days,
            (i) => Tab(
          text: S.t('day_n')
              .replaceFirst('{n}', '${i + 1}'),
        ),
      ),
    )
        : const SizedBox.shrink();

    final body = days == 0
        ? Expanded(
      child: Center(
        child: Text(S.t('set_days_first')),
      ),
    )
        : Expanded(
      child: TabBarView(
        controller: _tabs,
        children: List.generate(days, (dayIdx) {
          final rows = _cache[dayIdx] ?? [];
          if (_planId == 0) {
            return Center(
              child: Text(S.t('save_plan_first')),
            );
          }
          if (rows.isEmpty) {
            return Center(
              child: Text(S.t('empty_day')),
            );
          }
          return ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            onReorder: (a, b) => _reorder(dayIdx, a, b),
            itemBuilder: (_, i) {
              final r = rows[i];
              return Card(
                key: ValueKey(r['id']),
                child: ListTile(
                  leading: Icon(
                    r['type'] == 'meal'
                        ? Icons.restaurant
                        : Icons.fitness_center,
                  ),
                  title: Text(r['display'] ??
                      '${r['type']} ${r['ref_id']}'),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () => _deleteItem(
                        dayIdx, r['id'] as int),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _planId == 0 ? S.t('new_plan') : S.t('edit_plan'),
        ),
      ),
      floatingActionButton: _planId == 0
          ? null
          : FloatingActionButton.extended(
        onPressed: () => _addItem(_tabs.index),
        icon: const Icon(Icons.add),
        label: Text(S.t('add_item')),
      ),
      body: Column(
        children: [
          header,
          tabs,
          body,
        ],
      ),
    );
  }
}
