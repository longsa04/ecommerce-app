import 'package:flutter/material.dart';

// Shows a product image from either place:
// - a web link (starts with http)  -> loaded from Supabase Storage
// - an 'assets/...' path           -> loaded from inside the app
class ProductImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;

  const ProductImage(this.path, {super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.contain,
        // small spinner while the image downloads
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
        // grey icon if the image cannot load (no internet, wrong link)
        errorBuilder: (context, error, stack) => buildPlaceholder(),
      );
    }

    if (path.isEmpty) return buildPlaceholder();

    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => buildPlaceholder(),
    );
  }

  Widget buildPlaceholder() {
    return SizedBox(
      width: width,
      height: height,
      child: Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }
}
