import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Gambar berita dengan sudut proporsional dan fallback ikon kontekstual sesuai kategori.
class NewsImage extends StatelessWidget {
  const NewsImage({
    super.key,
    this.imageUrl,
    this.category,
    this.aspectRatio = 16 / 9,
    this.borderRadius = 8,
    this.width,
    this.height,
    this.darkFallback = false,
  });

  final String? imageUrl;
  final String? category;
  final double aspectRatio;
  final double borderRadius;
  final double? width;
  final double? height;
  final bool darkFallback;

  IconData _iconForCategory(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'politik':
        return Icons.account_balance_outlined;
      case 'ekonomi':
        return Icons.show_chart_rounded;
      case 'teknologi':
        return Icons.memory_rounded;
      case 'olahraga':
        return Icons.sports_soccer_rounded;
      case 'hiburan':
        return Icons.movie_outlined;
      case 'kesehatan':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.newspaper_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor =
        darkFallback ? const Color(0xFF1C2029) : AppColors.surfaceMuted;
    final iconColor =
        darkFallback ? const Color(0xFF8A909E) : AppColors.textSecondary;
    final iconSize = (width != null && width! < 100) ? 22.0 : 34.0;

    final placeholder = ColoredBox(
      color: bgColor,
      child: Center(
        child: Icon(
          _iconForCategory(category),
          size: iconSize,
          color: iconColor.withValues(alpha: 0.7),
        ),
      ),
    );

    final Widget imageContent = (imageUrl == null || imageUrl!.isEmpty)
        ? placeholder
        : Image.network(
            imageUrl!,
            fit: BoxFit.cover,
            width: width,
            height: height,
            errorBuilder: (_, _, _) => placeholder,
          );

    final Widget sizedContent = (width != null && height != null)
        ? SizedBox(width: width, height: height, child: imageContent)
        : AspectRatio(aspectRatio: aspectRatio, child: imageContent);

    if (borderRadius <= 0) {
      return sizedContent;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: sizedContent,
    );
  }
}
