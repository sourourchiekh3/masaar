import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/subscription_plans_repo.dart';

class SubscriptionPlanEditPage extends StatefulWidget {
  final Map<String, dynamic>? plan;
  const SubscriptionPlanEditPage({super.key, this.plan});

  @override
  State<SubscriptionPlanEditPage> createState() => _SubscriptionPlanEditPageState();
}

class _SubscriptionPlanEditPageState extends State<SubscriptionPlanEditPage> {
  final _repo = SubscriptionPlansRepo();

  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _monthsCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController(text: '0'); // en dinars/rial (affichage)
  final _currencyCtrl = TextEditingController(text: 'SAR');

  String _type = 'both';
  bool _isActive = true;
  bool _busy = false;

  String? _id;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    if (p != null) {
      _id = (p['id'] ?? '').toString();
      _nameCtrl.text = (p['name'] ?? '').toString();
      _descCtrl.text = (p['description'] ?? '').toString();
      _type = (p['type'] ?? 'both').toString();
      _monthsCtrl.text = (p['durationMonths'] ?? 1).toString();
      final priceCents = (p['priceCents'] ?? 0) as int;
      _priceCtrl.text = (priceCents / 100).toString();
      _currencyCtrl.text = (p['currency'] ?? 'SAR').toString();
      _isActive = (p['isActive'] ?? true) == true;
    }
  }

  int _toCents(String x) {
    final v = double.tryParse(x.replaceAll(',', '.')) ?? 0.0;
    return (v * 100).round();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final body = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        'type': _type,
        'durationMonths': int.tryParse(_monthsCtrl.text) ?? 1,
        'priceCents': _toCents(_priceCtrl.text),
        'currency': _currencyCtrl.text.trim().isEmpty ? 'SAR' : _currencyCtrl.text.trim(),
        'isActive': _isActive,
      };

      if (_id == null || _id!.isEmpty) {
        await _repo.create(body);
      } else {
        await _repo.update(_id!, body);
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _monthsCtrl.dispose();
    _priceCtrl.dispose();
    _currencyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = _id != null && _id!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit pack' : 'New pack')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(labelText: S.t('title')),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _type,
            items: const [
              DropdownMenuItem(value: 'nutrition', child: Text('Nutrition')),
              DropdownMenuItem(value: 'workout', child: Text('Workout')),
              DropdownMenuItem(value: 'both', child: Text('Both')),
            ],
            onChanged: (v) => setState(() => _type = v ?? 'both'),
            decoration: const InputDecoration(labelText: 'Type'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _monthsCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Duration (months)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Price (ex: 10.5)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _currencyCtrl,
            decoration: const InputDecoration(labelText: 'Currency'),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v),
            title: const Text('Active'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? '...' : S.t('save')),
          ),
        ],
      ),
    );
  }
}
