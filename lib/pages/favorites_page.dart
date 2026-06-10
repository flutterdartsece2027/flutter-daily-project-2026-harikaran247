import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../widgets/image_card.dart';
import 'manage_gallery_page.dart';

class FavoritesPage extends StatefulWidget {
  static const routeName = '/favorites';

  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();
    _favoritesService.favoritesNotifier.addListener(_onFavoritesChanged);
  }

  @override
  void dispose() {
    _favoritesService.favoritesNotifier.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _favoritesService.favorites;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Favorites'),
            if (favorites.isNotEmpty)
              Text(
                '${favorites.length} ${favorites.length == 1 ? 'image' : 'images'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: favorites.isEmpty
          ? const _EmptyFavoritesState()
          : Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                itemCount: favorites.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: (MediaQuery.of(context).size.width ~/ 300).clamp(1, 4),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, idx) => ImageCard(
                  image: favorites[idx],
                  onTap: () {},
                ),
              ),
            ),
    );
  }
}

class _EmptyFavoritesState extends StatefulWidget {
  const _EmptyFavoritesState();

  @override
  State<_EmptyFavoritesState> createState() => _EmptyFavoritesStateState();
}

class _EmptyFavoritesStateState extends State<_EmptyFavoritesState> with TickerProviderStateMixin {
  late AnimationController _heartController;
  late AnimationController _rotationController;
  late AnimationController _fadeInController;

  @override
  void initState() {
    super.initState();

    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _fadeInController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _heartController.dispose();
    _rotationController.dispose();
    _fadeInController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeInOut),
    );

    final rotationAnimation = Tween<double>(begin: -0.087, end: 0.087).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOut),
    );

    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeInController, curve: Curves.easeIn),
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: FadeTransition(
          opacity: fadeAnimation,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.9),
                  Colors.white.withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: Listenable.merge([_heartController, _rotationController]),
                  builder: (context, child) => Transform.scale(
                    scale: scaleAnimation.value,
                    child: Transform.rotate(
                      angle: rotationAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFFB7185).withOpacity(0.3),
                              const Color(0xFFFB7185).withOpacity(0.1),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_outline_rounded,
                          size: 90,
                          color: Color(0xFFFB7185),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                const Text(
                  'No Favorites Yet',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Images you mark as favorite will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, ManageGalleryPage.routeName),
                  icon: const Icon(Icons.image_rounded, size: 22),
                  label: const Text('Browse Gallery', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3D8DFF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 4,
                    shadowColor: const Color(0xFF3D8DFF).withOpacity(0.4),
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
