import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Gambar berita dengan sudut membulat proporsional dan fallback bersih.
class NewsImage extends StatelessWidget {
  const NewsImage({
    super.key,
    this.imageUrl,
    this.aspectRatio = 16 / 9,
    this.borderRadius = 10,
    this.width,
    this.height,
    this.darkFallback = false,
  });

  final String? imageUrl;
  final double aspectRatio;
  final double borderRadius;
  final double? width;
  final double? height;
  final bool darkFallback;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        darkFallback ? const Color(0xFF23324A) : AppColors.surfaceMuted;
    final iconColor =
        darkFallback ? const Color(0xFF8A99B2) : AppColors.textSecondary;
    final iconSize = (width != null && width! < 100) ? 22.0 : 32.0;

    final placeholder = ColoredBox(
      color: bgColor,
      child: Center(
        child: Icon(
          Icons.article_outlined,
          size: iconSize,
          color: iconColor.withValues(alpha: 0.65),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: sizedContent,
    );
  }
}
