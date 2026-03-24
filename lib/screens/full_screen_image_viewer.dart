import 'package:flutter/material.dart';

class FullScreenImage extends StatelessWidget {
  final String? imageUrl;

  const FullScreenImage({Key? key, this.imageUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use a fixed fallback tag so Hero never receives an empty/null string
    final String heroTag = (imageUrl != null && imageUrl!.isNotEmpty)
        ? imageUrl!
        : 'profile_image_fallback';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full screen image with zoom
          Center(
            child: imageUrl == null || imageUrl!.isEmpty
                ? const Icon(
              Icons.person,
              color: Colors.white,
              size: 100,
            )
                : InteractiveViewer(
              child: Hero(
                tag: heroTag,
                child: Image.network(
                  imageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.broken_image,
                      color: Colors.white,
                      size: 100,
                    );
                  },
                ),
              ),
            ),
          ),
          // Close button at top right (inside SafeArea so it clears the status bar)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}