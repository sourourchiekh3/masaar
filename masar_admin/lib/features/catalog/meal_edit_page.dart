import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/meals_repo.dart';
import '../../widgets/image_picker_uploader.dart';

class MealEditPage extends StatefulWidget {
  final Map<String, dynamic>? row;
  const MealEditPage({super.key, this.row});
  @override
  State<MealEditPage> createState() => _MealEditPageState();
}

class _MealEditPageState extends State<MealEditPage> {
  final _repo = MealsRepo();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _cal = TextEditingController();
  final _p = TextEditingController();
  final _c = TextEditingController();
  final _f = TextEditingController();
  String? _img;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final r = widget.row;
    if (r != null) {
      _title.text = r['title'] ?? '';
      _desc.text = r['description'] ?? '';
      _cal.text = (r['calories'] ?? '').toString();
      _p.text = (r['protein'] ?? '').toString();
      _c.text = (r['carbs'] ?? '').toString();
      _f.text = (r['fat'] ?? '').toString();
      _img = r['image_url'];
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final map = {
        if (widget.row?['id'] != null) 'id': widget.row!['id'],
        'title': _title.text.trim(),
        'description': _desc.text.trim(),
        'calories': int.tryParse(_cal.text),
        'protein': double.tryParse(_p.text),
        'carbs': double.tryParse(_c.text),
        'fat': double.tryParse(_f.text),
        'image_url': _img,
      };
      await _repo.upsert(map);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('something_went_wrong'))),
      );
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.row != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? S.t('edit_meal') : S.t('add_meal'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ImagePickerUploader(initialUrl: _img, prefix: 'meals', onChanged: (u){ _img = u; }),
          const SizedBox(height: 12),
          TextField(controller: _title, decoration: InputDecoration(labelText: S.t('title'))),
          const SizedBox(height: 12),
          TextField(controller: _desc, decoration: InputDecoration(labelText: S.t('description')), maxLines: 3),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _cal, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: S.t('calories')))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _p, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: S.t('protein')))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _c, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: S.t('carbs')))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _f, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: S.t('fat')))),
          ]),
          const SizedBox(height: 16),
          FilledButton(onPressed: _busy ? null : _save, child: Text(S.t('save'))),
        ],
      ),
    );
  }
}
