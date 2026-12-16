
import 'package:flutter/material.dart';

import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_image.dart';
import '../../shared/widgets/news_portal_logo.dart';
import '../../guest/data/dummy_news.dart';
import '../../guest/pages/news_detail_page.dart';
import 'member_bookmarks_page.dart';
import 'member_profile_page.dart';

class MemberHomePage extends StatefulWidget {
  final String token;

  const MemberHomePage({
    super.key,
    required this.token,
  });

  @override
  State<MemberHomePage> createState() => _MemberHomePageState();
}

class _MemberHomePageState extends State<MemberHomePage> {
  late Future<List<NewsItem>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _newsFuture = _loadNews();
  }

  Future<List<NewsItem>> _loadNews() async {
    final data = await ApiService.getArticles();

    return data.map((item) {
      final json = Map<String, dynamic>.from(item);
      final content = (json['content'] ?? '').toString();
      final date = (json['created_at'] ?? '').toString();

      return NewsItem(
        id: int.tryParse(json['id'].toString()) ?? 0,
        title: (json['title'] ?? '').toString(),
        summary: content.length > 120
            ? '${content.substring(0, 120)}...'
            : content,
        content: content,
        category: (json['category'] ?? json['category_name'] ?? 'Umum')
            .toString(),
        time: date,
        publishedAt: date,
        author: json['author']?.toString(),
        imageUrl: json['image_url']?.toString(),
        source: 'NewsHub',
        isBreaking: json['is_breaking'] == true ||
            json['is_breaking'] == 1 ||
            json['is_breaking'] == '1',
        views: int.tryParse((json['views'] ?? 0).toString()) ?? 0,
      );
    }).toList();
  }

  void _openDetail(NewsItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewsDetailPage(
          item: item,
          token: widget.token,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const NewsPortalLogo(badge: 'Member', onRedHeader: true),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmarks_outlined),
            tooltip: 'Tersimpan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MemberBookmarksPage(
                    token: widget.token,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profil',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MemberProfilePage(
                    token: widget.token,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<NewsItem>>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat berita.'),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _newsFuture = _loadNews();
                      });
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final articles = snapshot.data ?? [];

          if (articles.isEmpty) {
            return const Center(
              child: Text('Belum ada berita tersedia.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final item = articles[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openDetail(item),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NewsImage(
                        imageUrl: item.imageUrl,
                        aspectRatio: 16 / 9,
                        borderRadius: 0,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.category,
                              style: const TextStyle(
                                color: AppColors.primaryNavy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
