import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/image_model.dart';

class ImageFormDialog extends StatefulWidget {
  final ImageModel? initialImage;

  const ImageFormDialog({super.key, this.initialImage});

  @override
  State<ImageFormDialog> createState() => _ImageFormDialogState();
}

class _ImageFormDialogState extends State<ImageFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  Uint8List? _imageBytes; // web
  String? _imagePath;     // mobile
  bool _isLocal = false;
  String? _imageError;

  @override
  void initState() {
    super.initState();
    final img = widget.initialImage;
    if (img != null) {
      _titleController.text = img.title;
      _descriptionController.text = img.description;
      _imageBytes = img.imageBytes;
      _imagePath = (!kIsWeb && img.isLocal) ? img.imagePath : null;
      _isLocal = img.isLocal;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    // Block camera on web
    if (kIsWeb && source == ImageSource.camera) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera is not supported on Flutter Web.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imagePath = null;
          _isLocal = true;
          _imageError = null;
        });
      } else {
        setState(() {
          _imagePath = picked.path;
          _imageBytes = null;
          _isLocal = true;
          _imageError = null;
        });
      }
    } catch (e) {
      setState(() => _imageError = 'Could not pick image. Please try again.');
    }
  }

  void _save() {
    if (_formKey.currentState?.validate() != true) return;

    final hasExisting = widget.initialImage != null &&
        (widget.initialImage!.imageBytes != null ||
            widget.initialImage!.imagePath.isNotEmpty);
    final hasNew = _imageBytes != null ||
        (_imagePath != null && _imagePath!.isNotEmpty);

    if (!hasNew && !hasExisting) {
      setState(() => _imageError = 'Please select an image.');
      return;
    }

    final image = ImageModel(
      id: widget.initialImage?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      imagePath: _imagePath ?? widget.initialImage?.imagePath ?? '',
      isLocal: _isLocal,
      imageBytes: _imageBytes ?? widget.initialImage?.imageBytes,
      isFavorite: widget.initialImage?.isFavorite ?? false,
    );

    Navigator.of(context).pop(image);
  }

  Widget _buildPreview() {
    if (_imageBytes != null) {
      return Image.memory(_imageBytes!,
          width: double.infinity, height: 180, fit: BoxFit.cover);
    }
    if (!kIsWeb && _imagePath != null && _imagePath!.isNotEmpty) {
      return Image.file(File(_imagePath!),
          width: double.infinity, height: 180, fit: BoxFit.cover);
    }
    if (widget.initialImage != null) {
      return widget.initialImage!
          .buildImage(width: double.infinity, height: 180, fit: BoxFit.cover);
    }
    return const SizedBox(
      height: 180,
      child: Center(
        child: Icon(Icons.photo_library_outlined, size: 56, color: Colors.black26),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialImage != null;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: EdgeInsets.zero,
      content: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Image' : 'Add Image',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildPreview(),
              ),
              if (_imageError != null) ...[
                const SizedBox(height: 8),
                Text(_imageError!,
                    style: const TextStyle(color: Colors.red, fontSize: 13)),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      // visually disabled on web
                      onPressed: kIsWeb
                          ? () => ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Camera is not supported on Flutter Web.'),
                                  backgroundColor: Colors.orange,
                                ),
                              )
                          : () => _pickImage(ImageSource.camera),
                      icon: Icon(Icons.camera_alt_outlined,
                          color: kIsWeb ? Colors.grey : null),
                      label: Text('Camera',
                          style: TextStyle(
                              color: kIsWeb ? Colors.grey : null)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Image Title',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter a title.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Image Description',
                        prefixIcon: Icon(Icons.description_outlined),
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter a description.'
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(isEditing ? 'Save Changes' : 'Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
