
import 'package:flutter/material.dart';

import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/section_title.dart';
import '../data/dummy_news.dart';
import '../widgets/news_feed_item.dart';
import 'news_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();

  String _query = '';
  List<NewsItem> _articles = [];

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadArticles() async {
    try {
      final data = await ApiService.getArticles();

      if (!mounted) return;

      setState(() {
        final mapped = data.map<NewsItem>((item) {
          final content = item['content']?.toString() ?? '';
          final createdAt = item['created_at']?.toString() ?? '';
          final categoryValue = item['category'] ?? item['category_name'];
          final category = categoryValue is Map
              ? (categoryValue['name'] ?? '').toString()
              : (categoryValue?.toString() ?? '');

          return NewsItem(
            id: int.tryParse(item['id'].toString()) ?? 0,
            title: item['title']?.toString() ?? '',
            summary: content.length > 120
                ? '${content.substring(0, 120)}...'
                : content,
            content: content,
            category: category,
            time: createdAt,
            publishedAt: createdAt,
            author: item['author']?.toString(),
            imageUrl: item['image_url']?.toString(),
            source: 'NewsHub',
            views: int.tryParse((item['views'] ?? 0).toString()) ?? 0,
          );
        }).toList();
        _articles = mapped.isEmpty ? dummyAllNews : mapped;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _articles = dummyAllNews;
      });
    }
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.maybePop(context);
  }

  void _applyQuery(String value) {
    setState(() {
      _query = value;
      if (_controller.text != value) {
        _controller.text = value;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: value.length),
        );
      }
    });
  }

  void _openDetail(NewsItem item) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NewsDetailPage(item: item),
      ),
    );
  }

  List<NewsItem> _filterNews(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();

    if (q.isEmpty) return [];

    return _articles.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.content.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trimmed = _query.trim();
    final hasQuery = trimmed.isNotEmpty;
    final results = _filterNews(trimmed);
    final hotNews = _articles.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _handleBack,
        ),
        title: Text(
          'Pencarian',
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.divider),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ColoredBox(
                  color: AppColors.surface,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SearchInputBar(
                          controller: _controller,
                          hasQuery: hasQuery,
                          onChanged: (val) => setState(() => _query = val),
                          onClear: () => _applyQuery(''),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle('Popular Tags'),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final tag in _articles
                                .map((item) => item.category)
                                .toSet())
                              _PopularTagItem(
                                label: tag,
                                isSelected:
                                    trimmed.toLowerCase() == tag.toLowerCase(),
                                onTap: () => _applyQuery(
                                  trimmed.toLowerCase() == tag.toLowerCase()
                                      ? ''
                                      : tag,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 10),
                if (hasQuery)
                  _SearchResultsSection(
                    query: trimmed,
                    results: results,
                    onReset: () => _applyQuery(''),
                    onTapItem: _openDetail,
                  )
                else
                  _HotNewsSection(
                    items: hotNews,
                    onTapItem: _openDetail,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchInputBar extends StatelessWidget {
  const _SearchInputBar({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(4),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          filled: false,
          hintText: 'Cari judul atau kategori berita...',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

class _PopularTagItem extends StatelessWidget {
  const _PopularTagItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryNavy : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
        side: BorderSide(
          color: isSelected ? AppColors.primaryNavy : AppColors.divider,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(2),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _HotNewsSection extends StatelessWidget {
  const _HotNewsSection({
    required this.items,
    required this.onTapItem,
  });

  final List<NewsItem> items;
  final ValueChanged<NewsItem> onTapItem;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 2),
            child: SectionTitle('Hot News'),
          ),
          for (int i = 0; i < items.length; i++) ...[
            NewsFeedItem(
              item: items[i],
              compact: true,
              onTap: () => onTapItem(items[i]),
            ),
            if (i < items.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: AppColors.divider),
              ),
          ],
        ],
      ),
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  const _SearchResultsSection({
    required this.query,
    required this.results,
    required this.onReset,
    required this.onTapItem,
  });

  final String query;
  final List<NewsItem> results;
  final VoidCallback onReset;
  final ValueChanged<NewsItem> onTapItem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 2),
            child: SectionTitle(
              'Hasil Pencarian (${results.length})',
              trailing: TextButton(
                onPressed: onReset,
                child: const Text('Reset'),
              ),
            ),
          ),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Text(
                'Tidak ada berita yang cocok dengan "$query".',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            for (int i = 0; i < results.length; i++) ...[
              NewsFeedItem(
                item: results[i],
                compact: true,
                onTap: () => onTapItem(results[i]),
              ),
              if (i < results.length - 1)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
            ],
        ],
      ),
    );
  }
}
