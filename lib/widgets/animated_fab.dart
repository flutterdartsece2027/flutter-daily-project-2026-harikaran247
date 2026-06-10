import 'package:flutter/material.dart';

class AnimatedFAB extends StatefulWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const AnimatedFAB({super.key, required this.onCamera, required this.onGallery});

  @override
  State<AnimatedFAB> createState() => _AnimatedFABState();
}

class _AnimatedFABState extends State<AnimatedFAB> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _open = !_open;
    });
    if (_open) {
      _ctrl.forward();
    } else {
      _ctrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
          child: Column(
            children: [
              FloatingActionButton.extended(
                heroTag: 'camera',
                onPressed: () {
                  _toggle();
                  widget.onCamera();
                },
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Camera'),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.extended(
                heroTag: 'gallery',
                onPressed: () {
                  _toggle();
                  widget.onGallery();
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        FloatingActionButton(
          heroTag: 'main',
          onPressed: _toggle,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, child) {
              return Transform.rotate(angle: _ctrl.value * 0.75, child: const Icon(Icons.add));
            },
          ),
        ),
      ],
    );
  }
}
