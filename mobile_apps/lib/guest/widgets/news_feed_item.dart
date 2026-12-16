import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_image.dart';
import '../data/dummy_news.dart';

/// Baris daftar berita horizontal sesuai referensi Bold Modern:
/// thumbnail lanskap di kiri, judul tebal di atas, serta kategori & waktu publikasi di bawah.
class NewsFeedItem extends StatelessWidget {
  const NewsFeedItem({
    super.key,
    required this.item,
    required this.onTap,
    this.compact = false,
    this.highlightQuery,
  });

  final NewsItem item;
  final VoidCallback onTap;
  final bool compact;
  final String? highlightQuery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final thumbWidth = compact ? 92.0 : 108.0;
    final thumbHeight = compact ? 66.0 : 74.0;

    final baseTitleStyle = theme.textTheme.titleMedium?.copyWith(
          fontSize: compact ? 14 : 14.5,
          fontWeight: FontWeight.w700,
          height: 1.28,
          color: AppColors.textPrimary,
          letterSpacing: -0.2,
        ) ??
        const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          height: 1.28,
          color: AppColors.textPrimary,
        );

    final baseCategoryStyle = theme.textTheme.labelSmall?.copyWith(
          color: AppColors.primaryRed,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ) ??
        const TextStyle(
          color: AppColors.primaryRed,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: compact ? 11 : 13,
          horizontal: 16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NewsImage(
              imageUrl: item.imageUrl,
              category: item.category,
              width: thumbWidth,
              height: thumbHeight,
              borderRadius: 6,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHighlightedText(
                    text: item.title,
                    query: highlightQuery,
                    baseStyle: baseTitleStyle,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: _buildHighlightedText(
                          text: item.category,
                          query: highlightQuery,
                          baseStyle: baseCategoryStyle,
                          maxLines: 1,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '  •  ${item.time}  •  ${item.views}x dibaca',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightedText({
    required String text,
    required String? query,
    required TextStyle baseStyle,
    required int maxLines,
  }) {
    final q = query?.trim() ?? '';
    if (q.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = q.toLowerCase();
    if (!lowerText.contains(lowerQuery)) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final spans = <TextSpan>[];
    int start = 0;
    while (true) {
      final idx = lowerText.indexOf(lowerQuery, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: baseStyle));
      }
      spans.add(
        TextSpan(
          text: text.substring(idx, idx + q.length),
          style: baseStyle.copyWith(
            backgroundColor: AppColors.accentYellow.withValues(alpha: 0.48),
            color: AppColors.dark,
          ),
        ),
      );
      start = idx + q.length;
    }

    return Text.rich(
      TextSpan(children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
