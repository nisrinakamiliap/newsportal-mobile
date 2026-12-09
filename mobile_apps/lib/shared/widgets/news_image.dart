import 'package:flutter/material.dart';

/// Gambar berita. Jika [imageUrl] kosong atau gagal dimuat,
/// ditampilkan placeholder sederhana.
class NewsImage extends StatelessWidget {
  const NewsImage({super.key, this.imageUrl, this.aspectRatio = 16 / 9});

  final String? imageUrl;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 40,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: imageUrl == null
            ? placeholder
            : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
