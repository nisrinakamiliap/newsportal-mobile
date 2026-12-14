
import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';

class MemberBookmarksPage extends StatefulWidget {
  final String token;

  const MemberBookmarksPage({
    super.key,
    required this.token,
  });

  @override
  State<MemberBookmarksPage> createState() =>
      _MemberBookmarksPageState();
}

class _MemberBookmarksPageState extends State<MemberBookmarksPage> {
  List<dynamic> bookmarks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    try {
      final data = await ApiService.getBookmarks(widget.token);

      if (!mounted) return;

      setState(() {
        bookmarks = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil berita favorit: $e')),
      );
    }
  }

  Future<void> removeBookmark(int articleId) async {
    try {
      await ApiService.removeBookmark(
        token: widget.token,
        articleId: articleId,
      );

      if (!mounted) return;

      setState(() {
        bookmarks.removeWhere(
          (item) => int.tryParse(item['id'].toString()) == articleId,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berita dihapus dari favorit'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus favorit: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Berita Favorit'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : bookmarks.isEmpty
              ? const Center(
                  child: Text('Belum ada berita favorit.'),
                )
              : RefreshIndicator(
                  onRefresh: loadBookmarks,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookmarks.length,
                    itemBuilder: (context, index) {
                      final article = bookmarks[index];
                      final id = int.tryParse(
                        article['id'].toString(),
                      );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            article['title']?.toString() ??
                                'Tanpa Judul',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            article['category']?.toString() ??
                                'Berita',
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.bookmark_remove_outlined,
                              color: Colors.red,
                            ),
                            tooltip: 'Hapus dari favorit',
                            onPressed: id == null
                                ? null
                                : () => removeBookmark(id),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
