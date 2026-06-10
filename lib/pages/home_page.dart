import 'package:flutter/material.dart';

import '../models/image_model.dart';
import '../widgets/header_section.dart';
import '../widgets/image_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/image_form_dialog.dart';
import 'image_detail_dialog.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  static const routeName = '/home';

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final List<ImageModel> _images = [];
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchTextChanged);
    // Seed is handled by ManageGalleryPage; HomePage uses the same stream
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchTextChanged() {
    setState(() {
      _searchText = _searchController.text.trim();
    });
  }

  Future<void> _openImageForm({ImageModel? existingImage}) async {
    final result = await showDialog<ImageModel>(
      context: context,
      builder: (context) => ImageFormDialog(initialImage: existingImage),
    );

    if (result == null) {
      return;
    }
    if (!mounted) return;

    setState(() {
      if (existingImage == null) {
        _images.insert(0, result);
      } else {
        final index = _images.indexWhere((image) => image.id == existingImage.id);
        if (index != -1) {
          _images[index] = result;
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(existingImage == null ? 'Image Added Successfully' : 'Image Updated Successfully'),
      ),
    );
  }

  Future<void> _confirmDeleteImage(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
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
        );
      },
    );

    if (confirmed != true) {
      return;
    }
    if (!mounted) return;

    setState(() {
      _images.removeWhere((image) => image.id == id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Image Deleted Successfully')),
    );
  }

  Future<void> _openDetail(ImageModel image) async {
    await showDialog<void>(
      context: context,
      builder: (context) => ImageDetailDialog(image: image),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Logout'),
          content: const Text('Do you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged Out Successfully')),
    );

    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, LoginPage.routeName, (route) => false);
  }

  List<ImageModel> get _filteredImages {
    if (_searchText.isEmpty) return _images;
    final q = _searchText.toLowerCase();
    return _images.where((image) {
      return image.title.toLowerCase().contains(q) || image.description.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final images = _filteredImages;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Gallery'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Theme.of(context).colorScheme.surface, Theme.of(context).colorScheme.surface.withAlpha(250)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                const HeaderSection(title: 'My Gallery', subtitle: 'Capture and Store Memories'),
                const SizedBox(height: 18),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search memories by title',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: images.isEmpty
                      ? SizedBox(height: 320, child: EmptyState(onUpload: () => _openImageForm()))
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: images.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: (MediaQuery.of(context).size.width ~/ 300).clamp(1, 4),
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (context, idx) {
                            final image = images[idx];
                            return Hero(
                              tag: image.id,
                              child: ImageCard(
                                image: image,
                                onTap: () => _openDetail(image),
                                onEdit: () => _openImageForm(existingImage: image),
                                onDelete: () => _confirmDeleteImage(image.id),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openImageForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

