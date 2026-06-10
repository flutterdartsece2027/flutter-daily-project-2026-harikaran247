import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final VoidCallback onUpload;

  const EmptyState({super.key, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary]),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Theme.of(context).colorScheme.primary.withAlpha(51), blurRadius: 20)],
            ),
            child: const Icon(Icons.photo_album_outlined, color: Colors.white, size: 64),
          ),
          const SizedBox(height: 18),
          Text('Upload Your First Memory', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Capture beautiful moments and keep them safe in your portfolio.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          ElevatedButton(onPressed: onUpload, child: const Text('Add Memory')),
        ],
      ),
    );
  }
}
