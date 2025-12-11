import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/plans_repo.dart';
import '../../data/repos/client_plans_repo.dart';

class AssignPlanPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const AssignPlanPage({super.key, required this.user});

  @override
  State<AssignPlanPage> createState() => _AssignPlanPageState();
}

class _AssignPlanPageState extends State<AssignPlanPage> {
  final _plansRepo = PlansRepo();
  final _clientRepo = ClientPlansRepo();

  bool _loading = true;
  bool _saving = false;
  String? _error;

  List<Map<String, dynamic>> _plans = [];
  int? _selectedPlanId;
  DateTime _startDate = DateTime.now();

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
      _plans = await _plansRepo.list();
      if (_plans.isNotEmpty) {
        _selectedPlanId = _plans.first['id'] as int?;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _assign() async {
    if (_selectedPlanId == null) {
      setState(() => _error = S.t('choose_plan'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await _clientRepo.assignToUser(
        userId: widget.user['id'] as String,
        planId: _selectedPlanId!,
        startAt: _startDate,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (!mounted) return;
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, __, ___) {
        final fullName = (widget.user['fullName'] ?? '') as String;
        final email = (widget.user['email'] ?? '') as String;
        final title = fullName.isNotEmpty ? fullName : email;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              S.tf('assign_plan_to', {'name': title}),
            ),
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        (title.isNotEmpty ? title[0] : '?')
                            .toUpperCase(),
                      ),
                    ),
                    title: Text(title),
                    subtitle: Text(email),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  S.t('plan_single'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedPlanId,
                  isExpanded: true,
                  items: _plans.map((p) {
                    final name = (p['title'] ??
                        p['name'] ??
                        S.t('untitled_plan'))
                        .toString();
                    return DropdownMenuItem<int>(
                      value: p['id'] as int,
                      child: Text(name),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedPlanId = v),
                ),
                const SizedBox(height: 16),
                Text(
                  S.t('start_date'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${_startDate.day.toString().padLeft(2, '0')}/'
                          '${_startDate.month.toString().padLeft(2, '0')}/'
                          '${_startDate.year}',
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _pickDate,
                      child: Text(S.t('change')),
                    ),
                  ],
                ),
                const Spacer(),
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _assign,
                    child: _saving
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child:
                      CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Text(S.t('assign_btn')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
