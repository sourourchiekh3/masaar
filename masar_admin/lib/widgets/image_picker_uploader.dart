import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/lang.dart';
import '../data/supa.dart';

class ImagePickerUploader extends StatefulWidget {
  final String? initialUrl;
  final String prefix; // 'meals' or 'workouts'
  final void Function(String? url) onChanged;
  const ImagePickerUploader({super.key, this.initialUrl, required this.prefix, required this.onChanged});

  @override
  State<ImagePickerUploader> createState() => _ImagePickerUploaderState();
}

class _ImagePickerUploaderState extends State<ImagePickerUploader> {
  String? _url;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _url = widget.initialUrl;
  }

  Future<void> _pick() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (x == null) return;
    setState(() => _busy = true);
    try {
      final file = File(x.path);
      final url = await uploadImageToCatalog(file, prefix: widget.prefix);
      setState(() => _url = url);
      widget.onChanged(url);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _url == null ? S.t('pick_image') : S.t('change_image');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_url != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(_url!, height: 120, width: double.infinity, fit: BoxFit.cover),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: _busy ? null : _pick, icon: const Icon(Icons.image), label: Text(label)),
      ],
    );
  }
}
