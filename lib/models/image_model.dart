import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ImageModel {
  final String id;
  final String title;
  final String description;
  final String imagePath; // network URL | base64 data URI | local file path
  final bool isLocal;
  final bool isFavorite;
  final DateTime createdAt;
  final Uint8List? imageBytes; // transient: only used before save

  ImageModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    this.isLocal = false,
    this.isFavorite = false,
    this.imageBytes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  File? get file => (!kIsWeb && isLocal) ? File(imagePath) : null;

  bool get _isDataUri => imagePath.startsWith('data:image/');

  Uint8List? get _dataUriBytes {
    if (!_isDataUri) return null;
    final comma = imagePath.indexOf(',');
    if (comma == -1) return null;
    try {
      return base64Decode(imagePath.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  /// Platform-safe image widget.
  /// Priority: in-memory bytes → base64 data URI → local file → network URL → placeholder
  Widget buildImage({BoxFit fit = BoxFit.cover, double? width, double? height}) {
    // 1. In-memory bytes (freshly picked, not yet saved)
    if (imageBytes != null) {
      return Image.memory(
        imageBytes!,
        fit: fit, width: width, height: height,
        errorBuilder: _errorWidget,
      );
    }
    // 2. Base64 data URI (web images saved to Firestore)
    if (_isDataUri) {
      final bytes = _dataUriBytes;
      if (bytes != null) {
        return Image.memory(
          bytes,
          fit: fit, width: width, height: height,
          errorBuilder: _errorWidget,
        );
      }
    }
    // 3. Local file (mobile)
    if (!kIsWeb && isLocal && imagePath.isNotEmpty) {
      return Image.file(
        File(imagePath),
        fit: fit, width: width, height: height,
        errorBuilder: _errorWidget,
      );
    }
    // 4. Network URL
    if (imagePath.isNotEmpty && !_isDataUri) {
      return Image.network(
        imagePath,
        fit: fit, width: width, height: height,
        errorBuilder: _errorWidget,
      );
    }
    // 5. Fallback placeholder
    return const _BrokenImagePlaceholder();
  }

  static Widget _errorWidget(
      BuildContext context, Object error, StackTrace? stack) {
    return const _BrokenImagePlaceholder();
  }

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    return ImageModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imagePath: json['imagePath'] as String? ?? '',
      isLocal: json['isLocal'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'isLocal': isLocal,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ImageModel copyWith({
    String? title,
    String? description,
    String? imagePath,
    bool? isLocal,
    bool? isFavorite,
    Uint8List? imageBytes,
  }) {
    return ImageModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      isLocal: isLocal ?? this.isLocal,
      isFavorite: isFavorite ?? this.isFavorite,
      imageBytes: imageBytes ?? this.imageBytes,
      createdAt: createdAt,
    );
  }
}

class _BrokenImagePlaceholder extends StatelessWidget {
  const _BrokenImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EBF8),
      child: const Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 48,
          color: Color(0xFFB0B8C1),
        ),
      ),
    );
  }
}
