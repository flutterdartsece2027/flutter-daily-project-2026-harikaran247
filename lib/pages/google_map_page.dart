import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class GoogleMapPage extends StatefulWidget {
  static const routeName = '/map';

  const GoogleMapPage({super.key});

  @override
  State<GoogleMapPage> createState() => _GoogleMapPageState();
}

class _GoogleMapPageState extends State<GoogleMapPage> {
  final MapController _mapController = MapController();
  final LatLng _tamilNaduLatLng = LatLng(11.1271, 78.6569);

  LatLng _currentCenter = LatLng(11.1271, 78.6569);
  double _currentZoom = 7.0;

  @override
  void initState() {
    super.initState();
    _currentCenter = _tamilNaduLatLng;
    _currentZoom = 7.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OpenStreetMap'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _tamilNaduLatLng,
                          initialZoom: _currentZoom,
                          minZoom: 4,
                          maxZoom: 17,
                          onPositionChanged: (camera, _) {
                            setState(() {
                              _currentCenter = camera.center;
                              _currentZoom = camera.zoom;
                            });
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                            subdomains: const ['a', 'b', 'c'],
                            userAgentPackageName: 'com.example.flutter_1',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _tamilNaduLatLng,
                                width: 48,
                                height: 48,
                                child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        child: _MapStatusCard(
                          title: 'Tamil Nadu, India',
                          subtitle: 'Chennai • Coimbatore • Madurai',
                        ),
                      ),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: _CompassButton(onTap: _zoomToDefault),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 116,
                        child: Column(
                          children: [
                            _ZoomButton(
                              icon: Icons.add,
                              onTap: () => _changeZoom(1),
                            ),
                            const SizedBox(height: 12),
                            _ZoomButton(
                              icon: Icons.remove,
                              onTap: () => _changeZoom(-1),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: _ZoomButton(
                          icon: Icons.my_location,
                          onTap: () => _mapController.move(_tamilNaduLatLng, 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _MapLegendCard(
                title: 'OpenStreetMap View',
                description:
                    'Tiles show roads, city names, landmarks, country/state labels, and geographic details for Tamil Nadu.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _zoomToDefault() {
    _mapController.move(_tamilNaduLatLng, 7);
  }

  void _changeZoom(int delta) {
    final newZoom = (_currentZoom + delta).clamp(1.0, 18.0);
    setState(() {
      _currentZoom = newZoom;
    });
    _mapController.move(_currentCenter, _currentZoom);
  }
}

class _MapStatusCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _MapStatusCard({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _CompassButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CompassButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(Icons.explore_outlined, color: Colors.black87),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ZoomButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.96),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.black87),
      ),
    );
  }
}

class _MapLegendCard extends StatelessWidget {
  final String title;
  final String description;

  const _MapLegendCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
