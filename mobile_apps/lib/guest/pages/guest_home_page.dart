import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_image.dart';
import '../../shared/widgets/news_portal_logo.dart';
import '../data/dummy_news.dart';
import '../widgets/news_feed_item.dart';
import 'news_detail_page.dart';
import 'search_page.dart';

class GuestHomePage extends StatefulWidget {
  const GuestHomePage({super.key});

  @override
  State<GuestHomePage> createState() => _GuestHomePageState();
}

class _GuestHomePageState extends State<GuestHomePage> {
  int _navIndex = 0;
  String _selectedCategory = allCategoryLabel;
  bool _featuredBookmarked = false;

  bool _isLoading = false;
  String? _errorMessage;

  List<NewsItem> _articles = dummyAllNews;
  List<String> _categories = dummyCategories;

  bool get _isAll => _selectedCategory == allCategoryLabel;

  NewsItem? get _headline {
    if (_articles.isEmpty) return null;
    final breaking = _articles.where((item) => item.isBreaking);
    return breaking.isNotEmpty ? breaking.first : _articles.first;
  }

  List<NewsItem> get _latestNews {
    final headline = _headline;
    return _articles.where((item) {
      final isSelectedCategory = _isAll || item.category == _selectedCategory;
      final isNotHeadline = headline == null || item.id != headline.id;
      return isSelectedCategory && isNotHeadline;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadHomeData(initial: true);
  }

  Future<void> _loadHomeData({bool initial = false}) async {
    if (!initial && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final results = await Future.wait([
        ApiService.getArticles(),
        ApiService.getCategories(),
      ]);

      final articleData = results[0];
      final categoryData = results[1];

      final articles = articleData.map((data) {
        final json = Map<String, dynamic>.from(data as Map);
        final title = (json['title'] ?? '').toString();
        final content = (json['content'] ?? '').toString();
        final category =
            (json['category'] ?? json['category_name'] ?? 'Umum').toString();
        final createdAt = (json['created_at'] ?? '').toString();

        return NewsItem(
          id: int.tryParse(json['id'].toString()) ?? 0,
          title: title,
          summary: _createSummary(content),
          content: content,
          category: category,
          time: _formatRelativeTime(createdAt),
          publishedAt: _formatPublishedDate(createdAt),
          author: json['author']?.toString(),
          imageUrl: json['image_url']?.toString(),
          source: 'NewsPortal',
          isBreaking: json['is_breaking'] == true ||
              json['is_breaking'] == 1 ||
              json['is_breaking'] == '1',
          views: int.tryParse((json['views'] ?? 0).toString()) ?? 0,
        );
      }).toList();

      final categories = categoryData
          .map((data) {
            if (data is Map) {
              return (data['name'] ?? '').toString();
            }
            return data.toString();
          })
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList();

      if (!mounted) return;

      setState(() {
        _articles = articles.isEmpty ? dummyAllNews : articles;
        _categories = categories.isEmpty ? dummyCategories : categories;

        if (!_isAll && !_categories.contains(_selectedCategory)) {
          _selectedCategory = allCategoryLabel;
        }
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (_articles.isEmpty) _articles = dummyAllNews;
        if (_categories.isEmpty) _categories = dummyCategories;
        _isLoading = false;
        _errorMessage = null;
      });
    }
  }

  String _createSummary(String content) {
    final cleanContent = content.replaceAll('\n', ' ').trim();
    if (cleanContent.length <= 120) return cleanContent;
    return '${cleanContent.substring(0, 120).trim()}...';
  }

  String _formatPublishedDate(String date) {
    if (date.isEmpty) return 'Tanggal tidak tersedia';
    try {
      final parsed = DateTime.parse(date);
      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];
      return '${parsed.day} ${months[parsed.month - 1]} '
          '${parsed.year}, ${parsed.hour.toString().padLeft(2, '0')}:'
          '${parsed.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return date;
    }
  }

  String _formatRelativeTime(String date) {
    if (date.isEmpty) return 'Terbaru';
    try {
      final parsed = DateTime.parse(date);
      final difference = DateTime.now().difference(parsed);
      if (difference.isNegative || difference.inMinutes < 1) {
        return 'Baru saja';
      }
      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} menit lalu';
      }
      if (difference.inHours < 24) {
        return '${difference.inHours} jam lalu';
      }
      if (difference.inDays < 7) {
        return '${difference.inDays} hari lalu';
      }
      return _formatPublishedDate(date);
    } catch (_) {
      return 'Terbaru';
    }
  }

  void _openDetail(NewsItem item) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NewsDetailPage(item: item),
      ),
    );
  }

  void _showNewsroomMenu() {
    final allCats = [allCategoryLabel, ..._categories];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const NewsPortalLogo.onLight(fontSize: 19, iconSize: 24),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.dark,
                      ),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const Divider(height: 16),
                const Text(
                  'KANAL BERITA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final cat in allCats)
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () {
                          setState(() => _selectedCategory = cat);
                          Navigator.pop(sheetContext);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedCategory == cat
                                ? AppColors.primaryRed
                                : AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: _selectedCategory == cat
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildActiveTab(),
      bottomNavigationBar: _BoldBottomNav(
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
      ),
    );
  }

  Widget _buildActiveTab() {
    switch (_navIndex) {
      case 1:
        return SearchPage(
          onBack: () => setState(() => _navIndex = 0),
        );
      case 2:
        return const _BookmarkPlaceholderView();
      case 3:
        return const _ProfileGuestView();
      case 0:
      default:
        return _buildBoldModernHome();
    }
  }

  Widget _buildBoldModernHome() {
    final theme = Theme.of(context);
    final headline = _headline;
    final showHeadline =
        headline != null && (_isAll || headline.category == _selectedCategory);
    final latest = _latestNews;
    final tickerItems = _articles.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        toolbarHeight: 50,
        leadingWidth: 44,
        leading: IconButton(
          tooltip: 'Menu kanal',
          icon: const Icon(Icons.menu_rounded, size: 22, color: Colors.white),
          onPressed: _showNewsroomMenu,
        ),
        titleSpacing: 0,
        title: const NewsPortalLogo(
          fontSize: 19.5,
          iconSize: 23,
          onRedHeader: true,
        ),
        actions: [
          IconButton(
            tooltip: 'Cari berita',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.search_rounded,
              size: 21,
              color: Colors.white,
            ),
            onPressed: () => setState(() => _navIndex = 1),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 2),
            child: Center(
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
                child: InkWell(
                  borderRadius: BorderRadius.circular(5),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: AppColors.primaryRed,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: tickerItems.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(30),
                child: _IntegratedRedBreakingTicker(
                  items: tickerItems,
                  onTapItem: _openDetail,
                ),
              ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _buildHomeContent(
              theme: theme,
              headline: headline,
              showHeadline: showHeadline,
              latest: latest,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeContent({
    required ThemeData theme,
    required NewsItem? headline,
    required bool showHeadline,
    required List<NewsItem> latest,
  }) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryRed),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 42,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                'Berita belum dapat dimuat',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadHomeData,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // Komposisi editorial Berita Terbaru:
    // - 2 item pertama: daftar berita horizontal ringkas (tidak menumpuk foto besar tepat di bawah Hero!)
    // - Item ke-3 (jika ada): blok sorotan editorial dengan thumbnail lebar di atas latar #F4F5F7
    // - Sisanya: daftar berita horizontal dengan pemisah tipis
    final topHorizontalItems = latest.take(2).toList();
    final midFeatureItem = latest.length >= 3 ? latest[2] : null;
    final tailHorizontalItems =
        latest.length > 3 ? latest.sublist(3) : const <NewsItem>[];

    return RefreshIndicator(
      color: AppColors.primaryRed,
      onRefresh: _loadHomeData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _CategoryTabBar(
            categories: [allCategoryLabel, ..._categories],
            selectedCategory: _selectedCategory,
            onSelect: (category) =>
                setState(() => _selectedCategory = category),
          ),
          if (showHeadline && headline != null)
            _BoldFullBleedHero(
              item: headline,
              isBookmarked: _featuredBookmarked,
              onTap: () => _openDetail(headline),
              onToggleBookmark: () => setState(
                () => _featuredBookmarked = !_featuredBookmarked,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Berita Terbaru',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 21,
                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                ),
              ],
            ),
          ),
          if (latest.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 28,
              ),
              child: Text(
                _articles.isEmpty
                    ? 'Belum ada berita yang tersedia.'
                    : showHeadline
                        ? 'Belum ada berita terbaru lainnya di kategori ini.'
                        : 'Belum ada berita pada kategori $_selectedCategory.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else ...[
            for (int i = 0; i < topHorizontalItems.length; i++) ...[
              NewsFeedItem(
                item: topHorizontalItems[i],
                onTap: () => _openDetail(topHorizontalItems[i]),
              ),
              if (i < topHorizontalItems.length - 1)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 1, color: AppColors.border),
                ),
            ],
            if (midFeatureItem != null) ...[
              const SizedBox(height: 6),
              _MidFeedEditorialFeature(
                item: midFeatureItem,
                onTap: () => _openDetail(midFeatureItem),
              ),
              const SizedBox(height: 6),
            ],
            for (int i = 0; i < tailHorizontalItems.length; i++) ...[
              NewsFeedItem(
                item: tailHorizontalItems[i],
                onTap: () => _openDetail(tailHorizontalItems[i]),
              ),
              if (i < tailHorizontalItems.length - 1)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 1, color: AppColors.border),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Ticker Breaking News tipis (30px) yang terintegrasi langsung dengan Header Merah #E50914.
class _IntegratedRedBreakingTicker extends StatelessWidget {
  const _IntegratedRedBreakingTicker({
    required this.items,
    required this.onTapItem,
  });

  final List<NewsItem> items;
  final ValueChanged<NewsItem> onTapItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      decoration: BoxDecoration(
        color: AppColors.primaryRedDeep,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.16),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'BREAKING NEWS',
                style: TextStyle(
                  color: AppColors.primaryRed,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    InkWell(
                      onTap: () => onTapItem(items[i]),
                      child: Text(
                        '${items[i].category}: ${items[i].summary}',
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (i < items.length - 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '•',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Featured News full-bleed (tanpa margin card samping) persis seperti referensi Bold Modern:
/// foto besar komposisi kuat, badge merah, headline putih besar kontras tinggi, metadata ringkas.
class _BoldFullBleedHero extends StatelessWidget {
  const _BoldFullBleedHero({
    required this.item,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final NewsItem item;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 380),
      child: AspectRatio(
        aspectRatio: 4 / 3.85,
        child: Material(
          color: AppColors.dark,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NewsImage(
                  imageUrl: item.imageUrl,
                  category: item.category,
                  aspectRatio: 4 / 3.85,
                  borderRadius: 0,
                  darkFallback: true,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.18, 0.52, 1.0],
                      colors: [
                        Color(0x0A000000),
                        Color(0x8C0D0F14),
                        Color(0xF20D0F14),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 14,
                  child: Material(
                    color: const Color(0x78111318),
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: onToggleBookmark,
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.title,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.boldHeadline(
                          fontSize: 23.5,
                          height: 1.15,
                          color: Colors.white,
                          letterSpacing: -0.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${item.category}  •  ${item.time}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFD6DAE2),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Blok sorotan editorial di tengah daftar Berita Terbaru (variasi komposisi antara
/// horizontal news list di atas/bawah dengan satu featured article berlatar #F4F5F7).
class _MidFeedEditorialFeature extends StatelessWidget {
  const _MidFeedEditorialFeature({
    required this.item,
    required this.onTap,
  });

  final NewsItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryRed,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      item.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.time,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              NewsImage(
                imageUrl: item.imageUrl,
                category: item.category,
                aspectRatio: 16 / 9,
                borderRadius: 8,
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.boldHeadline(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.44,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTabBar extends StatelessWidget {
  const _CategoryTabBar({
    required this.categories,
    required this.selectedCategory,
    required this.onSelect,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (int i = 0; i < categories.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  right: i == categories.length - 1 ? 0 : 20,
                ),
                child: _CategoryTabItem(
                  label: categories[i],
                  isSelected: selectedCategory == categories[i],
                  onTap: () => onSelect(categories[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTabItem extends StatelessWidget {
  const _CategoryTabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(top: 9, bottom: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.primaryRed : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.dark : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _BoldBottomNav extends StatelessWidget {
  const _BoldBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<({String label, IconData icon, IconData activeIcon})>
      _items = [
    (
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Cari',
      icon: Icons.search_rounded,
      activeIcon: Icons.search_rounded,
    ),
    (
      label: 'Simpan',
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
    ),
    (
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++)
                Expanded(
                  child: _BottomNavButton(
                    label: _items[i].label,
                    icon: currentIndex == i
                        ? _items[i].activeIcon
                        : _items[i].icon,
                    isSelected: currentIndex == i,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primaryRed : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookmarkPlaceholderView extends StatelessWidget {
  const _BookmarkPlaceholderView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        title: const NewsPortalLogo(
          fontSize: 18.5,
          iconSize: 22,
          badge: 'Simpan',
          onRedHeader: true,
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bookmark_border_rounded,
                  size: 38,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum Ada Berita Tersimpan',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Masuk ke akun Member untuk menyimpan daftar bacaan ke akun Anda.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.login),
                  child: const Text('Masuk ke Akun'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileGuestView extends StatelessWidget {
  const _ProfileGuestView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        title: const NewsPortalLogo(
          fontSize: 18.5,
          iconSize: 22,
          badge: 'Profil',
          onRedHeader: true,
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const NewsPortalMark(size: 46, inverted: false),
                const SizedBox(height: 14),
                Text(
                  'Akses Pengunjung (Tamu)',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Masuk atau daftar akun Member untuk mengelola profil, bookmark, dan komentar berita.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.login),
                  child: const Text('Buka Halaman Login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
