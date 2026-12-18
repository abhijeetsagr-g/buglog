import 'dart:io';

import 'package:buglog/feature/feedback/bloc/feedback_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class MediaPage extends StatefulWidget {
  const MediaPage({super.key, required this.imagePicker, required this.onNext});

  final ImagePicker imagePicker;
  final VoidCallback onNext;

  @override
  State<MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {
  bool _picking = false;

  Future<void> _addMedia() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final files = await widget.imagePicker.pickMultipleMedia();
      if (!mounted || files.isEmpty) return;
      context.read<FeedbackBloc>().add(MediaAdded(files: files));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not add media. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<FeedbackBloc, FeedbackState>(
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                child: state.files.isEmpty
                    ? const Center(child: Text('No media added yet'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                            ),
                        itemCount: state.files.length,
                        itemBuilder: (context, index) {
                          final file = state.files[index];
                          return _MediaTile(
                            key: ValueKey(file.path),
                            file: file,
                            onRemove: () => context.read<FeedbackBloc>().add(
                              MediaRemoved(file: file),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _picking ? null : _addMedia,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(_picking ? 'Opening picker...' : 'Add media'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: widget.onNext,
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({super.key, required this.file, required this.onRemove});

  final XFile file;
  final VoidCallback onRemove;

  static const _imageExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.webp',
    '.bmp',
    '.heic',
  };

  bool get _isImage {
    final path = file.path.toLowerCase();
    final dot = path.lastIndexOf('.');
    if (dot == -1) return true;
    return _imageExtensions.contains(path.substring(dot));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _isImage
              ? Image.file(
                  File(file.path),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(
                        color: Colors.black12,
                        child: Icon(Icons.image_not_supported_outlined),
                      ),
                )
              : const ColoredBox(
                  color: Colors.black12,
                  child: Icon(Icons.videocam_outlined),
                ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.close),
            onPressed: onRemove,
          ),
        ),
      ],
    );
  }
}
