import 'package:flutter/material.dart';

import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_portal_logo.dart';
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
  bool _isRefreshing = false;
  List<NewsItem> _articles = dummyAllNews;
  final List<String> _recentSearches = [];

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

  Future<void> _loadArticles({bool showSpinner = false}) async {
    if (showSpinner && mounted) {
      setState(() => _isRefreshing = true);
    }
    try {
      final data = await ApiService.getArticles();
      if (!mounted) return;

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
          time: createdAt.isEmpty ? 'Terbaru' : createdAt,
          publishedAt: createdAt.isEmpty ? 'Terbaru' : createdAt,
          author: item['author']?.toString(),
          imageUrl: item['image_url']?.toString(),
          source: 'NewsPortal',
          views: int.tryParse((item['views'] ?? 0).toString()) ?? 0,
        );
      }).toList();

      setState(() {
        _articles = mapped.isEmpty ? dummyAllNews : mapped;
        _isRefreshing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRefreshing = false);
    }
  }

  void _recordRecentSearch(String raw) {
    final cleaned = raw.trim();
    if (cleaned.length < 2) return;
    _recentSearches.removeWhere(
      (entry) => entry.toLowerCase() == cleaned.toLowerCase(),
    );
    _recentSearches.insert(0, cleaned);
    if (_recentSearches.length > 5) {
      _recentSearches.removeRange(5, _recentSearches.length);
    }
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.maybePop(context);
  }

  void _applyQuery(String value, {bool saveRecent = false}) {
    setState(() {
      _query = value;
      if (saveRecent && value.trim().isNotEmpty) {
        _recordRecentSearch(value);
      }
      if (_controller.text != value) {
        _controller.text = value;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: value.length),
        );
      }
    });
  }

  void _openDetail(NewsItem item) {
    if (_query.trim().isNotEmpty) {
      setState(() => _recordRecentSearch(_query));
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NewsDetailPage(item: item),
      ),
    );
  }

  List<NewsItem> _filterNews(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return const [];

    return _articles.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.content.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _query.trim();
    final hasQuery = trimmed.isNotEmpty;
    final results = _filterNews(trimmed);
    final trendingNews = _articles.take(5).toList();
    final trendingTopics = _articles
        .map((item) => item.category)
        .where((cat) => cat.trim().isNotEmpty)
        .toSet()
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: _handleBack,
        ),
        titleSpacing: 0,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NewsPortalMark(size: 22, inverted: true),
            SizedBox(width: 9),
            Text(
              'Pencarian',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _isRefreshing
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryRed,
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 28),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _BoldSearchInputBar(
                              controller: _controller,
                              hasQuery: hasQuery,
                              onChanged: (val) => setState(() => _query = val),
                              onSubmitted: (val) =>
                                  _applyQuery(val, saveRecent: true),
                              onClear: () => _applyQuery(''),
                            ),
                            if (!hasQuery) ...[
                              const SizedBox(height: 18),
                              SectionTitle(
                                'Pencarian Terakhir',
                                trailing: _recentSearches.isEmpty
                                    ? null
                                    : TextButton(
                                        onPressed: () => setState(
                                          _recentSearches.clear,
                                        ),
                                        child: const Text('Hapus'),
                                      ),
                              ),
                              if (_recentSearches.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.only(top: 2, bottom: 4),
                                  child: Text(
                                    'Belum ada kata kunci yang dicari pada sesi ini.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final term in _recentSearches)
                                        _RecentSearchChip(
                                          label: term,
                                          onTap: () => _applyQuery(term),
                                          onRemove: () => setState(
                                            () => _recentSearches.remove(term),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                            const SizedBox(height: 18),
                            const SectionTitle('Topik Trending'),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final topic in trendingTopics)
                                  _TrendingTopicChip(
                                    label: topic,
                                    isSelected: trimmed.toLowerCase() ==
                                        topic.toLowerCase(),
                                    onTap: () => _applyQuery(
                                      trimmed.toLowerCase() ==
                                              topic.toLowerCase()
                                          ? ''
                                          : topic,
                                      saveRecent: trimmed.toLowerCase() !=
                                          topic.toLowerCase(),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      if (hasQuery)
                        _SearchResultsSection(
                          query: trimmed,
                          results: results,
                          onReset: () => _applyQuery(''),
                          onTapItem: _openDetail,
                        )
                      else
                        _TrendingNewsSection(
                          items: trendingNews,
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

class _BoldSearchInputBar extends StatelessWidget {
  const _BoldSearchInputBar({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasQuery ? AppColors.dark : AppColors.border,
          width: hasQuery ? 1.4 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          filled: false,
          hintText: 'Cari berita, topik, atau peristiwa...',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primaryRed,
            size: 21,
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 19,
                  ),
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
        ),
      ),
    );
  }
}

class _RecentSearchChip extends StatelessWidget {
  const _RecentSearchChip({
    required this.label,
    required this.onTap,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.history_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              InkResponse(
                onTap: onRemove,
                radius: 12,
                child: const Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendingTopicChip extends StatelessWidget {
  const _TrendingTopicChip({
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
      color: isSelected ? AppColors.primaryRed : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: isSelected ? AppColors.primaryRed : AppColors.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.trending_up_rounded,
                size: 14,
                color: isSelected ? Colors.white : AppColors.primaryRed,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendingNewsSection extends StatelessWidget {
  const _TrendingNewsSection({
    required this.items,
    required this.onTapItem,
  });

  final List<NewsItem> items;
  final ValueChanged<NewsItem> onTapItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: SectionTitle('Sorotan Utama'),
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
              child: Divider(height: 1, color: AppColors.border),
            ),
        ],
      ],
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 2),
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.manage_search_rounded,
                    size: 40,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Berita Tidak Ditemukan',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tidak ada hasil yang cocok dengan "$query". Coba kata kunci atau topik trending lainnya.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (int i = 0; i < results.length; i++) ...[
            NewsFeedItem(
              item: results[i],
              compact: true,
              highlightQuery: query,
              onTap: () => onTapItem(results[i]),
            ),
            if (i < results.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: AppColors.border),
              ),
          ],
      ],
    );
  }
}
