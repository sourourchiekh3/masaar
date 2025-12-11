import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/lang.dart';
import '../data/supa.dart'; // pour uploadVideo()

class VideoPickerUploader extends StatefulWidget {
  final String? initialUrl;
  final String prefix; // tu peux le laisser pour le futur si tu veux
  final ValueChanged<String?> onChanged;

  const VideoPickerUploader({
    super.key,
    required this.initialUrl,
    required this.prefix,
    required this.onChanged,
  });

  @override
  State<VideoPickerUploader> createState() => _VideoPickerUploaderState();
}

class _VideoPickerUploaderState extends State<VideoPickerUploader> {
  final _picker = ImagePicker();
  bool _uploading = false;
  String? _url;

  @override
  void initState() {
    super.initState();
    _url = widget.initialUrl;
  }

  Future<void> _pickAndUpload() async {
    final picked = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 20),
    );
    if (picked == null) return;

    setState(() => _uploading = true);

    try {
      final file = File(picked.path);

      // ⬇️ on utilise directement le helper de supa.dart
      final url = await uploadVideo(file);

      setState(() => _url = url);
      widget.onChanged(url);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  void _clear() {
    setState(() => _url = null);
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.t('workout_video')),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).dividerColor,
                  ),
                ),
                child: _uploading
                    ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(S.t('uploading')),
                  ],
                )
                    : _url == null
                    ? Text(
                  S.t('no_video_selected'),
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
                )
                    : Row(
                  children: [
                    const Icon(Icons.videocam),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _url!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _uploading ? null : _pickAndUpload,
              icon: const Icon(Icons.file_upload),
              tooltip: S.t('upload'),
            ),
            if (_url != null)
              IconButton(
                onPressed: _uploading ? null : _clear,
                icon: const Icon(Icons.clear),
                tooltip: S.t('remove'),
              ),
          ],
        ),
      ],
    );
  }
}
