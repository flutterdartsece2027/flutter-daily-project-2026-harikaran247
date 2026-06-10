import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/image_model.dart';
import '../services/image_service.dart';
import '../services/favorites_service.dart';
import '../services/notification_service.dart';
import 'login_page.dart';
import '../services/auth_service.dart';
import 'manage_gallery_page.dart';
import 'favorites_page.dart';
import 'gallery_screen.dart';
import 'google_map_page.dart';

class DashboardPage extends StatefulWidget {
  static const routeName = '/dashboard';

  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  final _favoritesService = FavoritesService();
  final _notificationService = NotificationService();
  late AnimationController _animationController;
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _favoritesService.favoritesNotifier.addListener(_onFavoritesChanged);
    _notificationService.init().then((_) {
      _notificationService.enabled.addListener(_onNotificationChanged);
      setState(() {
        _notificationsEnabled = _notificationService.isEnabled;
      });
    });
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _favoritesService.favoritesNotifier.removeListener(_onFavoritesChanged);
    _notificationService.enabled.removeListener(_onNotificationChanged);
    _animationController.dispose();
    super.dispose();
  }

  void _onNotificationChanged() {
    setState(() {
      _notificationsEnabled = _notificationService.isEnabled;
    });
  }

  void _onFavoritesChanged() => setState(() {});

  Future<void> _logout(BuildContext context) async {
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

    if (!context.mounted || confirmed != true) return;

    AuthService.logout();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged Out Successfully')),
    );

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, LoginPage.routeName, (route) => false);
  }

  void _openFavorites() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const FavoritesPage(),
        ),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  int _getCrossAxisCount(double width) {
    if (width > 1200) return 4;
    if (width > 800) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final favCount = _favoritesService.count;
    final currentDate = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

    return Scaffold(
      body: StreamBuilder<List<ImageModel>>(
        stream: ImageService.streamImages(),
        initialData: ImageService.sampleImages,
        builder: (context, snapshot) {
          final allImages = snapshot.data ?? ImageService.sampleImages;
          final recentImages = allImages.take(6).toList();
          final totalImages = allImages.length;
          final featuredImage = allImages.isNotEmpty ? allImages.first : null;
          return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F7FA), Color(0xFFE8EBF8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // Modern Header
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF3D8DFF), Color(0xFF8862FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 32,
                                backgroundColor: Colors.white.withOpacity(0.3),
                                child: const Icon(Icons.person, color: Colors.white, size: 32),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Welcome Back, User 👋',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      currentDate,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.85),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Notification toggle
                              IconButton(
                                icon: Icon(
                                  _notificationsEnabled ? Icons.notifications_active : Icons.notifications_off,
                                  color: Colors.white,
                                ),
                                tooltip: _notificationsEnabled ? 'Notifications On' : 'Notifications Off',
                                onPressed: () async {
                                  final newVal = !_notificationsEnabled;
                                  await _notificationService.setEnabled(newVal);
                                  if (!mounted) return;
                                  setState(() => _notificationsEnabled = newVal);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(newVal ? 'Notifications enabled' : 'Notifications disabled')),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.logout_outlined, color: Colors.white),
                                tooltip: 'Logout',
                                onPressed: () => _logout(context),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.photo_library_outlined, color: Colors.white, size: 28),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    'Manage your gallery beautifully',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Content
            SliverPadding(
              padding: const EdgeInsets.all(32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Statistics Cards
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 20,
                        childAspectRatio: 1.8,
                        children: [
                          _AnimatedStatCard(
                            icon: Icons.photo_library_rounded,
                            label: 'Total Images',
                            value: totalImages,
                            color: const Color(0xFF3D8DFF),
                            delay: 0,
                            animation: _animationController,
                          ),
                          _AnimatedStatCard(
                            icon: Icons.favorite_rounded,
                            label: 'Favorites',
                            value: favCount,
                            color: const Color(0xFFFB7185),
                            delay: 100,
                            animation: _animationController,
                          ),
                          _AnimatedStatCard(
                            icon: Icons.folder_rounded,
                            label: 'Categories',
                            value: 4,
                            color: const Color(0xFF22C55E),
                            delay: 200,
                            animation: _animationController,
                          ),
                          _AnimatedStatCard(
                            icon: Icons.remove_red_eye_rounded,
                            label: 'Most Viewed',
                            value: 128,
                            color: const Color(0xFFFF9500),
                            delay: 300,
                            animation: _animationController,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // Featured Image Section
                  Text(
                    'Featured Image',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 20),
                  _FeaturedImageBanner(image: featuredImage),

                  const SizedBox(height: 40),

                  // Quick Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Quick Actions',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 2.5,
                        children: [
                          _LargeQuickActionCard(
                            icon: Icons.image_rounded,
                            label: 'Gallery',
                            subtitle: 'Browse all images',
                            color: const Color(0xFF3D8DFF),
                            onTap: () => Navigator.pushNamed(context, ManageGalleryPage.routeName),
                          ),
                          _LargeQuickActionCard(
                            icon: Icons.favorite_rounded,
                            label: 'Favorites',
                            subtitle: '$favCount favorites',
                            color: const Color(0xFFFB7185),
                            onTap: _openFavorites,
                          ),
                          _LargeQuickActionCard(
                            icon: Icons.map_rounded,
                            label: 'Map',
                            subtitle: 'Open location view',
                            color: const Color(0xFF22C55E),
                            onTap: () => Navigator.pushNamed(context, GoogleMapPage.routeName),
                          ),
                          _LargeQuickActionCard(
                            icon: Icons.cloud_rounded,
                            label: 'API Gallery',
                            subtitle: 'Images from server',
                            color: const Color(0xFF8862FF),
                            onTap: () => Navigator.pushNamed(context, GalleryScreen.routeName),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // Recent Images
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Images',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, ManageGalleryPage.routeName),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('View All'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          side: const BorderSide(color: Color(0xFF3D8DFF), width: 2),
                          foregroundColor: const Color(0xFF3D8DFF),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount == 1 ? 1 : (crossAxisCount == 2 ? 2 : 3),
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: recentImages.length,
                        itemBuilder: (context, index) {
                          final image = recentImages[index];
                          final isFavorite = _favoritesService.isFavorite(image.id);
                          return _ModernImageCard(
                            image: image,
                            isFavorite: isFavorite,
                            onToggleFavorite: () => _favoritesService.toggleFavorite(image),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
          );
        },
      ),
    );
  }
}

class _AnimatedStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final int delay;
  final AnimationController animation;

  const _AnimatedStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.delay,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    final slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(delay / 1000, (delay + 400) / 1000, curve: Curves.easeOut),
    ));

    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animation,
        curve: Interval(delay / 1000, (delay + 400) / 1000),
      ),
    );

    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: _StatCard(icon: icon, label: label, value: value, color: color),
      ),
    );
  }
}

class _StatCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_hover ? 1.03 : 1.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                Colors.white.withOpacity(0.9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_hover ? 0.25 : 0.15),
                blurRadius: _hover ? 20 : 15,
                spreadRadius: _hover ? 2 : 0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(widget.icon, color: widget.color, size: 32),
              ),
              const Spacer(),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.value}',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: widget.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedImageBanner extends StatefulWidget {
  final ImageModel? image;

  const _FeaturedImageBanner({required this.image});

  @override
  State<_FeaturedImageBanner> createState() => _FeaturedImageBannerState();
}

class _FeaturedImageBannerState extends State<_FeaturedImageBanner> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    if (widget.image == null) {
      return Container(
        height: 400,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(32),
        ),
        child: const Center(child: Text('No featured image')),
      );
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 400,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_hover ? 0.3 : 0.2),
              blurRadius: _hover ? 30 : 20,
              spreadRadius: _hover ? 2 : 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.image!.buildImage(fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Positioned(
                left: 32,
                right: 32,
                bottom: 32,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.image!.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.image!.description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, ManageGalleryPage.routeName),
                      icon: const Icon(Icons.collections_rounded),
                      label: const Text('View Gallery'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3D8DFF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LargeQuickActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _LargeQuickActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  State<_LargeQuickActionCard> createState() => _LargeQuickActionCardState();
}

class _LargeQuickActionCardState extends State<_LargeQuickActionCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_hover ? 1.05 : 1.0),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          elevation: _hover ? 12 : 4,
          shadowColor: widget.color.withOpacity(0.3),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: widget.color, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModernImageCard extends StatefulWidget {
  final ImageModel image;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const _ModernImageCard({
    required this.image,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<_ModernImageCard> createState() => _ModernImageCardState();
}

class _ModernImageCardState extends State<_ModernImageCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.identity()..scale(_hover ? 1.02 : 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_hover ? 0.15 : 0.08),
                blurRadius: _hover ? 20 : 15,
                spreadRadius: _hover ? 2 : 0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        transform: Matrix4.identity()..scale(_hover ? 1.1 : 1.0),
                        child: widget.image.buildImage(
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: widget.onToggleFavorite,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: const Color(0xFFFB7185),
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.image.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.image.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded, size: 14, color: Colors.black38),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('MMM d, yyyy').format(widget.image.createdAt),
                            style: const TextStyle(fontSize: 12, color: Colors.black38),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
