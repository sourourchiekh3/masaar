import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/workouts_repo.dart';
import '../../widgets/image_picker_uploader.dart';
import '../../widgets/video_picker_uploader.dart'; // <-- nouveau

class WorkoutEditPage extends StatefulWidget {
  final Map<String, dynamic>? row;
  const WorkoutEditPage({super.key, this.row});
  @override
  State<WorkoutEditPage> createState() => _WorkoutEditPageState();
}

class _WorkoutEditPageState extends State<WorkoutEditPage> {
  final _repo = WorkoutsRepo();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _dur = TextEditingController();
  String _level = 'beginner';
  String? _img;
  String? _videoUrl; // <-- au lieu de TextEditingController
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final r = widget.row;
    if (r != null) {
      _title.text = r['title'] ?? '';
      _desc.text = r['description'] ?? '';
      _dur.text = (r['duration_min'] ?? '').toString();
      _level = r['level'] ?? 'beginner';
      _img = r['image_url'];
      _videoUrl = r['video_url']; // <-- pré-remplissage
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final map = {
        if (widget.row?['id'] != null) 'id': widget.row!['id'],
        'title': _title.text.trim(),
        'description': _desc.text.trim(),
        'duration_min': int.tryParse(_dur.text),
        'video_url': _videoUrl,        // <-- URL renvoyée par l’upload
        'level': _level,
        'image_url': _img,
      };
      await _repo.upsert(map);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.row != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? S.t('edit_workout') : S.t('add_workout')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // image
          ImagePickerUploader(
            initialUrl: _img,
            prefix: 'workouts',
            onChanged: (u) {
              _img = u;
            },
          ),
          const SizedBox(height: 12),

          // vidéo
          VideoPickerUploader(
            initialUrl: _videoUrl,
            prefix: 'workouts_videos',
            onChanged: (u) {
              _videoUrl = u;
            },
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: S.t('title')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            decoration: InputDecoration(labelText: S.t('description')),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _level,
                  items: [
                    DropdownMenuItem(
                      value: 'beginner',
                      child: Text(S.t('beginner')),
                    ),
                    DropdownMenuItem(
                      value: 'intermediate',
                      child: Text(S.t('intermediate')),
                    ),
                    DropdownMenuItem(
                      value: 'advanced',
                      child: Text(S.t('advanced')),
                    ),
                  ],
                  onChanged: (v) => setState(() => _level = v ?? 'beginner'),
                  decoration: InputDecoration(labelText: S.t('level')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _dur,
                  keyboardType: TextInputType.number,
                  decoration:
                  InputDecoration(labelText: S.t('duration_min')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(S.t('save')),
          ),
        ],
      ),
    );
  }
}
