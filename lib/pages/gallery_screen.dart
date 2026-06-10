import 'package:flutter/material.dart';
import '../models/picsum_image.dart';
import '../services/gallery_service.dart';

/// Gallery Screen - Displays images from API
/// This screen demonstrates:
/// - API Integration
/// - FutureBuilder for async data
/// - Pull-to-refresh functionality
/// - Loading and error states
/// - Responsive GridView

class GalleryScreen extends StatefulWidget {
  static const routeName = '/api-gallery';

  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  // Future that holds the API call result
  // Future represents a value that will be available in the future
  late Future<List<PicsumImage>> _imagesFuture;

  // Current page number for pagination
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    // Initialize the API call when screen loads
    _loadImages();
  }

  /// Loads images from API
  void _loadImages() {
    setState(() {
      // Assign the Future returned by API call
      _imagesFuture = GalleryService.fetchImages(
        page: _currentPage,
        limit: 20,
      );
    });
  }

  /// Handles pull-to-refresh action
  Future<void> _handleRefresh() async {
    setState(() {
      _currentPage = 1; // Reset to first page
    });
    _loadImages();
    // Wait a moment for the API call to complete
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('API Gallery'),
            Text(
              'Images from Picsum API',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Refresh button to manually reload images
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _handleRefresh,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F7FA), Color(0xFFE8EBF8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: RefreshIndicator(
          // Pull-to-refresh widget
          // User can pull down to refresh the data
          onRefresh: _handleRefresh,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  /// Builds the main content using FutureBuilder
  Widget _buildContent() {
    /* 
     * WHAT IS FUTUREBUILDER?
     * 
     * FutureBuilder is a widget that builds itself based on the state of a Future.
     * 
     * It has 3 main states:
     * 1. ConnectionState.waiting - Still loading (show loading indicator)
     * 2. ConnectionState.done with data - Success (show the data)
     * 3. ConnectionState.done with error - Failed (show error message)
     * 
     * Benefits:
     * - Automatically rebuilds when Future completes
     * - Handles loading and error states
     * - Clean separation of async logic and UI
     */

    return FutureBuilder<List<PicsumImage>>(
      // The Future to watch
      future: _imagesFuture,

      // Builder function called whenever Future state changes
      builder: (context, snapshot) {
        // Check the connection state
        if (snapshot.connectionState == ConnectionState.waiting) {
          // STATE 1: Loading - API call is in progress
          return _buildLoadingState();
        } else if (snapshot.hasError) {
          // STATE 2: Error - API call failed
          return _buildErrorState(snapshot.error.toString());
        } else if (snapshot.hasData) {
          // STATE 3: Success - API call succeeded
          final images = snapshot.data!;

          if (images.isEmpty) {
            return _buildEmptyState();
          }

          return _buildImageGrid(images);
        } else {
          // Unexpected state
          return _buildEmptyState();
        }
      },
    );
  }

  /// Loading State - Shows while fetching data from API
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3D8DFF)),
          ),
          SizedBox(height: 20),
          Text(
            'Loading images from API...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  /// Error State - Shows when API call fails
  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red,
          ),
          const SizedBox(height: 20),
          const Text(
            'Failed to load images',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _handleRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3D8DFF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  /// Empty State - Shows when no images are returned
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.image_not_supported_outlined,
            size: 80,
            color: Colors.black26,
          ),
          const SizedBox(height: 20),
          const Text(
            'No images found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _handleRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3D8DFF),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Image Grid - Displays images in a responsive grid
  Widget _buildImageGrid(List<PicsumImage> images) {
    /* 
     * WHAT IS GRIDVIEW.BUILDER?
     * 
     * GridView.builder is a widget that creates a scrollable grid of items.
     * 
     * Key features:
     * - Lazy loading: Only builds visible items (efficient for large lists)
     * - Responsive: Adapts to screen size
     * - Scrollable: Automatically handles scrolling
     * 
     * Parameters:
     * - gridDelegate: Defines the grid layout (columns, spacing, etc.)
     * - itemCount: Total number of items
     * - itemBuilder: Function that builds each grid item
     */

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate number of columns based on screen width
        final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);

        return GridView.builder(
          // Grid configuration
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16, // Horizontal space between items
            mainAxisSpacing: 16, // Vertical space between items
            childAspectRatio: 0.8, // Width/height ratio of each item
          ),

          // Total number of items in grid
          itemCount: images.length,

          // Builder function - creates widget for each item
          itemBuilder: (context, index) {
            final image = images[index];
            return _ImageCard(image: image);
          },
        );
      },
    );
  }

  /// Calculates number of columns based on screen width
  /// Responsive design for different screen sizes
  int _getCrossAxisCount(double width) {
    if (width > 1200) return 4; // Desktop: 4 columns
    if (width > 800) return 3; // Tablet: 3 columns
    if (width > 600) return 2; // Large phone: 2 columns
    return 1; // Small phone: 1 column
  }
}

/// Image Card Widget - Displays a single image with details
class _ImageCard extends StatefulWidget {
  final PicsumImage image;

  const _ImageCard({required this.image});

  @override
  State<_ImageCard> createState() => _ImageCardState();
}

class _ImageCardState extends State<_ImageCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.identity()..scale(_hover ? 1.05 : 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_hover ? 0.2 : 0.1),
                blurRadius: _hover ? 20 : 10,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image from API
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Network Image - loaded from server
                      Image.network(
                        widget.image.downloadUrl,
                        fit: BoxFit.cover,
                        // Loading builder - shows while image is downloading
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        // Error builder - shows if image fails to load
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 50,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                      // Gradient overlay for text readability
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image ID from API
                              Text(
                                'ID: ${widget.image.id}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Author name from API
                              Text(
                                'By ${widget.image.author}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Image dimensions
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.photo_size_select_large,
                            size: 16,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.image.width} × ${widget.image.height}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.cloud_download_outlined,
                        size: 20,
                        color: Color(0xFF3D8DFF),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
