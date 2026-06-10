import 'package:flutter/material.dart';

import '../models/image_model.dart';
import '../services/image_service.dart';
import '../services/favorites_service.dart';
import 'image_detail_dialog.dart';
import 'image_edit_page.dart';

class ManageGalleryPage extends StatefulWidget {
  static const routeName = '/manage-gallery';

  const ManageGalleryPage({super.key});

  @override
  State<ManageGalleryPage> createState() => _ManageGalleryPageState();
}

class _ManageGalleryPageState extends State<ManageGalleryPage> {
  final TextEditingController _searchController = TextEditingController();
  final _favoritesService = FavoritesService();
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _favoritesService.favoritesNotifier.addListener(_onFavoritesChanged);
    // Seed after login — user is authenticated here so rules allow the write
    ImageService.seedSampleImagesIfEmpty();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _favoritesService.favoritesNotifier.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) setState(() {});
  }

  void _onSearchChanged() {
    setState(() => _searchText = _searchController.text.trim());
  }

  // ── Add / Edit ─────────────────────────────────────────────────────────────

  Future<void> _openImageForm({ImageModel? existingImage}) async {
    final ImageModel? result = await Navigator.push<ImageModel>(
      context,
      MaterialPageRoute(
        builder: (_) => ImageEditPage(initialImage: existingImage),
      ),
    );

    if (result == null || !mounted) return;

    try {
      if (existingImage == null) {
        // ADD: save new document to Firestore
        await ImageService.addImage(result);
      } else {
        // EDIT: update existing document in Firestore
        await ImageService.updateImage(result);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(existingImage == null
              ? 'Image Added Successfully'
              : 'Image Updated Successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ── Delete ─────────────────────────────────────────────────────────────────

  Future<void> _confirmDelete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete Image'),
        content: const Text('Are you sure you want to delete this image?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      // DELETE: remove document from Firestore
      await ImageService.deleteImage(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image Deleted Successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ── Detail dialog ──────────────────────────────────────────────────────────

  Future<void> _openDetail(ImageModel image) async {
    final action = await showDialog<ImageDetailAction>(
      context: context,
      builder: (context) => ImageDetailDialog(image: image),
    );

    if (!mounted) return;
    if (action == ImageDetailAction.edit) {
      await _openImageForm(existingImage: image);
    } else if (action == ImageDetailAction.delete) {
      await _confirmDelete(image.id);
    }
  }

  // ── Filter ─────────────────────────────────────────────────────────────────

  List<ImageModel> _filterImages(List<ImageModel> all) {
    if (_searchText.isEmpty) return all;
    final q = _searchText.toLowerCase();
    return all
        .where((img) =>
            img.title.toLowerCase().contains(q) ||
            img.description.toLowerCase().contains(q))
        .toList();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<List<ImageModel>>(
          stream: ImageService.streamImages(),
          initialData: ImageService.sampleImages,
          builder: (context, snap) {
            final count = snap.data?.length ?? 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Images'),
                Text('$count total images', style: theme.textTheme.bodySmall),
              ],
            );
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.surface,
                theme.colorScheme.surface.withAlpha(250),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search field
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by title or description',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 24),

              // Firestore real-time stream
              Expanded(
                child: StreamBuilder<List<ImageModel>>(
                  stream: ImageService.streamImages(),
                  initialData: ImageService.sampleImages,
                  builder: (context, snapshot) {
                    // Error state — show retry instead of infinite spinner
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            const Text('Failed to load images',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Text('${snapshot.error}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.black54, fontSize: 13)),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => setState(() {}),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    // Use initialData while waiting — no blank spinner
                    final allImages =
                        snapshot.data ?? ImageService.sampleImages;
                    final images = _filterImages(allImages);

                    // Empty state
                    if (images.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.photo_library_outlined,
                                size: 64, color: Colors.black26),
                            const SizedBox(height: 16),
                            Text(
                              _searchText.isEmpty
                                  ? 'No images yet. Tap + to add one.'
                                  : 'No images match your search.',
                              style:
                                  const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      );
                    }

                    return LayoutBuilder(builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth > 900
                          ? 3
                          : constraints.maxWidth > 640
                              ? 2
                              : 1;
                      return GridView.builder(
                        itemCount: images.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.88,
                        ),
                        itemBuilder: (context, index) {
                          final image = images[index];
                          final isFav =
                              _favoritesService.isFavorite(image.id);
                          return _ImageListCard(
                            image: image,
                            isFavorite: isFav,
                            onTap: () => _openDetail(image),
                            onEdit: () => _openImageForm(existingImage: image),
                            onDelete: () => _confirmDelete(image.id),
                            onToggleFavorite: () =>
                                _favoritesService.toggleFavorite(image),
                          );
                        },
                      );
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openImageForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Image'),
      ),
    );
  }
}

// ── Image Card ────────────────────────────────────────────────────────────────

class _ImageListCard extends StatelessWidget {
  final ImageModel image;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;

  const _ImageListCard({
    required this.image,
    required this.isFavorite,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: InkWell(
              onTap: onTap,
              child: image.buildImage(fit: BoxFit.cover),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(image.title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(
                    image.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.black54, height: 1.35),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Added: ${image.createdAt.toString().split(' ')[0]}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black45),
                        ),
                      ),
                      IconButton(
                        onPressed: onToggleFavorite,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: const Color(0xFFFB7185),
                        ),
                        tooltip: isFavorite
                            ? 'Remove from favorites'
                            : 'Add to favorites',
                      ),
                      IconButton(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit,
                            color: Color(0xFF3D8DFF)),
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline,
                            color: Color(0xFFFB7185)),
                        tooltip: 'Delete',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
