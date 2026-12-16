import 'package:flutter/material.dart';

import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_portal_logo.dart';
import 'admin_article_form_page.dart';

class AdminArticlesPage extends StatefulWidget {
  final String token;

  const AdminArticlesPage({
    super.key,
    required this.token,
  });

  @override
  State<AdminArticlesPage> createState() => _AdminArticlesPageState();
}

class _AdminArticlesPageState extends State<AdminArticlesPage> {
  late Future<List<dynamic>> articlesFuture;

  @override
  void initState() {
    super.initState();
    articlesFuture = ApiService.getArticles();
  }

  void refreshArticles() {
    setState(() {
      articlesFuture = ApiService.getArticles();
    });
  }

  Future<void> openArticleForm({
    Map<String, dynamic>? article,
  }) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AdminArticleFormPage(
          token: widget.token,
          article: article,
        ),
      ),
    );

    if (result == true && mounted) {
      refreshArticles();
    }
  }

  Future<void> deleteArticle(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Berita'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus berita ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteArticle(
        token: widget.token,
        id: id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berita berhasil dihapus'),
        ),
      );

      refreshArticles();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus berita: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NewsPortalMark(size: 22, inverted: true),
            SizedBox(width: 9),
            Flexible(child: Text('Manajemen Berita')),
          ],
        ),
        actions: [
          IconButton(
            onPressed: refreshArticles,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openArticleForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Berita'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: articlesFuture,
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
                  Text('Gagal memuat berita: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: refreshArticles,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final articles = snapshot.data ?? [];

          if (articles.isEmpty) {
            return const Center(
              child: Text('Belum ada berita.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: articles.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final article = Map<String, dynamic>.from(
                articles[index],
              );

              final id = int.tryParse(
                article['id'].toString(),
              );

              return Card(
                color: Colors.white,
                elevation: 1,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  title: Text(
                    article['title']?.toString() ??
                        'Tanpa judul',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      article['category']?.toString() ??
                          'Kategori tidak tersedia',
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit berita',
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () {
                          if (id != null) {
                            openArticleForm(article: article);
                          }
                        },
                      ),
                      IconButton(
                        tooltip: 'Hapus berita',
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          if (id != null) {
                            deleteArticle(id);
                          }
                        },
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
