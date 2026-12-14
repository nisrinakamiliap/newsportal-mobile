
import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_image.dart';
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

  bool _isLoading = true;
  String? _errorMessage;

  List<NewsItem> _articles = [];
  List<String> _categories = [];

  bool get _isAll => _selectedCategory == allCategoryLabel;

  NewsItem? get _headline {
    if (_articles.isEmpty) return null;

    final breaking = _articles.where((item) => item.isBreaking);

    return breaking.isNotEmpty ? breaking.first : _articles.first;
  }

  List<NewsItem> get _latestNews {
    final headline = _headline;

    return _articles.where((item) {
      final isSelectedCategory =
          _isAll || item.category == _selectedCategory;

      final isNotHeadline = headline == null || item.id != headline.id;

      return isSelectedCategory && isNotHeadline;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    if (mounted) {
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

      final articleData = results[0] as List<dynamic>;
      final categoryData = results[1] as List<dynamic>;

      final articles = articleData.map((data) {
        final json = Map<String, dynamic>.from(data);

        final title = (json['title'] ?? '').toString();
        final content = (json['content'] ?? '').toString();

        final category = (json['category'] ??
                json['category_name'] ??
                'Umum')
            .toString();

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
          source: 'NewsHub',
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
        _articles = articles;
        _categories = categories;

        if (!_isAll && !_categories.contains(_selectedCategory)) {
          _selectedCategory = allCategoryLabel;
        }

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  String _createSummary(String content) {
    final cleanContent = content.trim();

    if (cleanContent.length <= 120) {
      return cleanContent;
    }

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
      final now = DateTime.now();
      final difference = now.difference(parsed);

      if (difference.isNegative) return 'Baru saja';
      if (difference.inMinutes < 1) return 'Baru saja';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildActiveTab(),
      bottomNavigationBar: _EditorialBottomNav(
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
        return _buildEditorialHome();
    }
  }

  Widget _buildEditorialHome() {
    final theme = Theme.of(context);
    final headline = _headline;

    final showHeadline = headline != null &&
        (_isAll || headline.category == _selectedCategory);

    final latest = _latestNews;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('NewsHub'),
            const SizedBox(width: 4),
            Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                color: AppColors.accentRed,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.login),
              child: const Text('Login'),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.divider),
        ),
      ),
      body: SafeArea(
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
        child: CircularProgressIndicator(),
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
                size: 44,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                'Berita belum dapat dimuat',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Periksa koneksi dan pastikan backend NewsHub sedang berjalan.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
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

    return RefreshIndicator(
      onRefresh: _loadHomeData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (showHeadline && headline != null)
            ColoredBox(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: _FeaturedNewsHero(
                  item: headline,
                  isBookmarked: _featuredBookmarked,
                  onTap: () => _openDetail(headline),
                  onToggleBookmark: () {
                    setState(() {
                      _featuredBookmarked = !_featuredBookmarked;
                    });
                  },
                ),
              ),
            ),
          _CategoryTabBar(
            categories: [
              allCategoryLabel,
              ..._categories,
            ],
            selectedCategory: _selectedCategory,
            onSelect: (category) {
              setState(() => _selectedCategory = category);
            },
          ),
          const SizedBox(height: 8),
          ColoredBox(
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                else
                  for (int i = 0; i < latest.length; i++) ...[
                    NewsFeedItem(
                      item: latest[i],
                      onTap: () => _openDetail(latest[i]),
                    ),
                    if (i < latest.length - 1)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(
                          height: 1,
                          color: AppColors.divider,
                        ),
                      ),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedNewsHero extends StatelessWidget {
  const _FeaturedNewsHero({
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
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Material(
          color: AppColors.primaryNavy,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NewsImage(
                  imageUrl: item.imageUrl,
                  aspectRatio: 16 / 10,
                  borderRadius: 0,
                  darkFallback: true,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.45, 1.0],
                      colors: [
                        Color(0x380B1019),
                        Color(0x660B1019),
                        Color(0xE00B1019),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (item.isBreaking)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.accentRed,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3.5,
                                ),
                                child: Text(
                                  'Breaking News',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                          InkResponse(
                            onTap: onToggleBookmark,
                            radius: 18,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              height: 1.28,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${item.category}  •  ${item.source}  •  ${item.time}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFFDCE1EA),
                              fontSize: 12,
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
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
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
        padding: const EdgeInsets.only(top: 11, bottom: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? AppColors.primaryNavy
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? AppColors.primaryNavy
                : AppColors.textSecondary,
            fontSize: 13.5,
            fontWeight:
                isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _EditorialBottomNav extends StatelessWidget {
  const _EditorialBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<({String label, IconData icon, IconData activeIcon})>
      _items = [
    (
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Search',
      icon: Icons.search_rounded,
      activeIcon: Icons.search_rounded,
    ),
    (
      label: 'Bookmark',
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
    ),
    (
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1),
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
    final color =
        isSelected ? AppColors.primaryNavy : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 24,
            height: 2,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primaryNavy
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 6),
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight:
                  isSelected ? FontWeight.w700 : FontWeight.w500,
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
        backgroundColor: AppColors.surface,
        title: Text(
          'Bookmark',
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
                  size: 36,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Penyimpanan Berita Belum Aktif',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fitur daftar bacaan tersimpan belum diimplementasikan pada mode tamu.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 13,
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

class _ProfileGuestView extends StatelessWidget {
  const _ProfileGuestView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'Profile',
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 36,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Akses Pengunjung (Tamu)',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Halaman profil pengguna belum tersedia pada modul tamu. Silakan masuk melalui halaman Login.',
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
