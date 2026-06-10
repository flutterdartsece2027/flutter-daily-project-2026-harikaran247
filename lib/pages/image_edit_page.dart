import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/image_model.dart';

// Allowed image extensions
const _allowedExtensions = {'jpg', 'jpeg', 'png', 'webp', 'gif'};

bool _isValidExtension(String fileName) {
  final ext = fileName.split('.').last.toLowerCase();
  return _allowedExtensions.contains(ext);
}

class ImageEditPage extends StatefulWidget {
  final ImageModel? initialImage;

  const ImageEditPage({super.key, this.initialImage});

  @override
  State<ImageEditPage> createState() => _ImageEditPageState();
}

class _ImageEditPageState extends State<ImageEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  Uint8List? _imageBytes; // web: picked image bytes
  String? _imagePath;     // mobile: picked file path
  String? _imageError;
  String? _fileName;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final img = widget.initialImage;
    _titleController = TextEditingController(text: img?.title ?? '');
    _descriptionController = TextEditingController(text: img?.description ?? '');
    _imageBytes = img?.imageBytes;
    _imagePath = (!kIsWeb && img != null && img.isLocal) ? img.imagePath : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ── Pickers ────────────────────────────────────────────────────────────────

  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (picked == null) return;

      // Validate file extension
      if (!_isValidExtension(picked.name)) {
        setState(() => _imageError =
            'Invalid file type. Please select a JPG, PNG, or WebP image.');
        return;
      }

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        // Validate file signature (magic bytes)
        if (!_hasValidImageSignature(bytes)) {
          setState(() => _imageError =
              'File does not appear to be a valid image.');
          return;
        }
        setState(() {
          _imageBytes = bytes;
          _imagePath = null;
          _fileName = picked.name;
          _imageError = null;
        });
      } else {
        setState(() {
          _imagePath = picked.path;
          _imageBytes = null;
          _fileName = picked.name;
          _imageError = null;
        });
      }
    } catch (e) {
      setState(() => _imageError = 'Could not pick image. Please try again.');
    }
  }

  /// Checks first bytes for JPEG (FFD8FF), PNG (89504E47), WebP (52494646)
  bool _hasValidImageSignature(Uint8List bytes) {
    if (bytes.length < 4) return false;
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) { return true; }
    // PNG: 89 50 4E 47
    if (bytes[0] == 0x89 && bytes[1] == 0x50 &&
        bytes[2] == 0x4E && bytes[3] == 0x47) { return true; }
    // WebP: RIFF....WEBP
    if (bytes[0] == 0x52 && bytes[1] == 0x49 &&
        bytes[2] == 0x46 && bytes[3] == 0x46) { return true; }
    return false;
  }

  Future<void> _openCamera() async {
    // Camera is NOT supported on Flutter Web
    if (kIsWeb) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera is not supported on Flutter Web. Please use Gallery.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (picked == null) return;
      setState(() {
        _imagePath = picked.path;
        _imageBytes = null;
        _fileName = picked.name;
        _imageError = null;
      });
    } catch (e) {
      setState(() => _imageError = 'Could not open camera. Please try again.');
    }
  }

  void _showPickerSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8F0FE),
                child: Icon(Icons.photo_library_rounded, color: Color(0xFF3D8DFF)),
              ),
              title: const Text('Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () { Navigator.pop(context); _pickFromGallery(); },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    kIsWeb ? Colors.grey.shade200 : const Color(0xFFE8F0FE),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: kIsWeb ? Colors.grey : const Color(0xFF3D8DFF),
                ),
              ),
              title: Text(
                kIsWeb
                    ? 'Camera (not available on Web)'
                    : 'Open Camera',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: kIsWeb ? Colors.grey : Colors.black87,
                ),
              ),
              onTap: () { Navigator.pop(context); _openCamera(); },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ── Save ───────────────────────────────────────────────────────────────────

  void _onSave() {
    if (_formKey.currentState?.validate() != true) return;

    final hasExisting = widget.initialImage != null &&
        widget.initialImage!.imagePath.isNotEmpty;
    final hasNew = _imageBytes != null ||
        (_imagePath != null && _imagePath!.isNotEmpty);

    if (!hasNew && !hasExisting) {
      setState(() => _imageError = 'Please select an image.');
      return;
    }

    // On web: encode bytes to base64 data URI so it persists in Firestore
    String resolvedPath;
    if (_imageBytes != null) {
      final ext = _fileName?.split('.').last.toLowerCase() ?? 'jpeg';
      final mime = ext == 'png' ? 'image/png'
          : ext == 'webp' ? 'image/webp'
          : 'image/jpeg';
      resolvedPath = 'data:$mime;base64,${base64Encode(_imageBytes!)}';
    } else {
      resolvedPath = _imagePath ?? widget.initialImage?.imagePath ?? '';
    }

    final result = ImageModel(
      id: widget.initialImage?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      imagePath: resolvedPath,
      isLocal: _imagePath != null && _imagePath!.isNotEmpty && !kIsWeb,
      imageBytes: null, // never carry bytes past save — use imagePath
      isFavorite: widget.initialImage?.isFavorite ?? false,
      createdAt: widget.initialImage?.createdAt,
    );

    Navigator.of(context).pop(result);
  }

  // ── Preview ────────────────────────────────────────────────────────────────

  bool get _hasAnyImage =>
      _imageBytes != null ||
      (_imagePath != null && _imagePath!.isNotEmpty) ||
      (widget.initialImage?.imageBytes != null) ||
      (widget.initialImage != null &&
          widget.initialImage!.imagePath.isNotEmpty);

  Widget _buildPreview() {
    // 1. Freshly picked on web
    if (_imageBytes != null) {
      return Image.memory(_imageBytes!,
          fit: BoxFit.cover, width: double.infinity);
    }
    // 2. Freshly picked on mobile
    if (!kIsWeb && _imagePath != null && _imagePath!.isNotEmpty) {
      return Image.file(File(_imagePath!),
          fit: BoxFit.cover, width: double.infinity);
    }
    // 3. Existing image (edit mode)
    if (widget.initialImage != null) {
      return widget.initialImage!
          .buildImage(fit: BoxFit.cover, width: double.infinity);
    }
    return _EmptyPreview(hasError: false);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialImage != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Image' : 'Add Image')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Preview
                        GestureDetector(
                          onTap: _showPickerSheet,
                          child: Container(
                            height: 240,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _imageError != null
                                    ? Colors.red
                                    : Colors.grey.shade300,
                                width: 1.5,
                              ),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: _hasAnyImage
                                ? _buildPreview()
                                : _EmptyPreview(hasError: false),
                          ),
                        ),

                        if (_imageError != null) ...[
                          const SizedBox(height: 6),
                          Text(_imageError!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12)),
                        ],

                        // File info
                        if (_fileName != null) ...[
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.attach_file,
                                size: 16, color: Colors.black45),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(_fileName!,
                                  style: const TextStyle(
                                      fontSize: 13, color: Colors.black54),
                                  overflow: TextOverflow.ellipsis),
                            ),
                            if (_imageBytes != null)
                              Text(
                                '${(_imageBytes!.lengthInBytes / 1024).toStringAsFixed(1)} KB',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black45),
                              ),
                          ]),
                        ],

                        const SizedBox(height: 16),

                        // Upload button
                        OutlinedButton.icon(
                          onPressed: _showPickerSheet,
                          icon: const Icon(Icons.upload_rounded),
                          label: Text(
                              !_hasAnyImage ? 'Upload Image' : 'Change Image'),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),

                        const SizedBox(height: 24),

                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            prefixIcon: Icon(Icons.title),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Please enter a title.'
                                  : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _descriptionController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            prefixIcon: Icon(Icons.description_outlined),
                            alignLabelWithHint: true,
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Please enter a description.'
                                  : null,
                        ),

                        const SizedBox(height: 28),

                        Row(children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _onSave,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3D8DFF),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                  isEditing ? 'Save Changes' : 'Save'),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  final bool hasError;
  const _EmptyPreview({required this.hasError});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          hasError
              ? Icons.broken_image_rounded
              : Icons.add_photo_alternate_rounded,
          size: 64,
          color: Colors.black26,
        ),
        const SizedBox(height: 12),
        Text(
          hasError ? 'Could not load image' : 'Tap to select an image',
          style: const TextStyle(color: Colors.black45, fontSize: 14),
        ),
      ],
    );
  }
}
