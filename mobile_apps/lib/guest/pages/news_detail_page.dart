
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/services/api_service.dart';
import '../../shared/widgets/news_image.dart';
import '../data/dummy_news.dart';

class NewsDetailPage extends StatefulWidget {
  const NewsDetailPage({
    super.key,
    required this.item,
    this.token,
  });

  final NewsItem item;
  final String? token;

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  bool _bookmarked = false;
  bool _isSending = false;
  bool _isReacting = false;
  bool _isLoadingDetail = true;

  int _likeCount = 0;
  int _dislikeCount = 0;
  String? _myReaction;

  final TextEditingController _commentController =
      TextEditingController();

  late Future<List<dynamic>> _commentsFuture;
  late Future<List<NewsItem>> _relatedFuture;

  bool get _isMember =>
      widget.token != null && widget.token!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadComments();
    _loadRelated();
    _loadArticleDetail();
  }

  void _loadRelated() {
    _relatedFuture = _fetchRelated();
  }

  Future<List<NewsItem>> _fetchRelated() async {
    try {
      final data = await ApiService.getArticles();
      final articles = data.map<NewsItem>((item) {
        final content = item['content']?.toString() ?? '';
        final createdAt = item['created_at']?.toString() ?? '';
        final categoryValue =
            item['category'] ?? item['category_name'];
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
        );
      }).toList();

      final related = articles
          .where((item) =>
              item.id != widget.item.id &&
              item.category.toLowerCase() ==
                  widget.item.category.toLowerCase())
          .take(3)
          .toList();

      if (related.isNotEmpty) return related;
    } catch (_) {}

    return dummyAllNews
        .where((item) =>
            item.id != widget.item.id &&
            item.category.toLowerCase() ==
                widget.item.category.toLowerCase())
        .take(3)
        .toList();
  }

  void _loadComments() {
    _commentsFuture = ApiService.getComments(
      widget.item.id,
      token: widget.token,
    );
  }

  Future<void> _loadArticleDetail() async {
    try {
      final data = await ApiService.getArticleDetail(
        widget.item.id,
        token: widget.token,
      );

      if (!mounted) return;

      setState(() {
        _likeCount = int.tryParse(
              data['like_count'].toString(),
            ) ??
            0;

        _dislikeCount = int.tryParse(
              data['dislike_count'].toString(),
            ) ??
            0;

        _myReaction = data['my_reaction']?.toString();

        if (_myReaction == 'null') {
          _myReaction = null;
        }

        _bookmarked = data['bookmarked'] == true ||
            data['bookmarked'].toString() == '1';
        _isLoadingDetail = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingDetail = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat detail interaksi: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final comment = _commentController.text.trim();

    if (comment.isEmpty || !_isMember) return;

    setState(() {
      _isSending = true;
    });

    try {
      await ApiService.addComment(
        widget.token!,
        widget.item.id,
        comment,
      );

      if (!mounted) return;

      _commentController.clear();

      setState(() {
        _loadComments();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Komentar berhasil ditambahkan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan komentar: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _deleteComment(int commentId) async {
    if (!_isMember) return;

    try {
      await ApiService.deleteComment(
        token: widget.token!,
        commentId: commentId,
      );

      if (!mounted) return;

      setState(() {
        _loadComments();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Komentar berhasil dihapus.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus komentar: $e'),
        ),
      );
    }
  }

  // ======================================
  // LIKE DAN DISLIKE
  // ======================================

  Future<void> _setReaction(String reaction) async {
    if (!_isMember || _isReacting) return;

    final newReaction =
        _myReaction == reaction ? 'none' : reaction;

    setState(() {
      _isReacting = true;
    });

    try {
      await ApiService.setReaction(
        token: widget.token!,
        articleId: widget.item.id,
        reactionType: newReaction,
      );

      if (!mounted) return;

      setState(() {
        if (_myReaction == 'like') {
          _likeCount--;
        } else if (_myReaction == 'dislike') {
          _dislikeCount--;
        }

        if (newReaction == 'like') {
          _likeCount++;
          _myReaction = 'like';
        } else if (newReaction == 'dislike') {
          _dislikeCount++;
          _myReaction = 'dislike';
        } else {
          _myReaction = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan reaksi: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isReacting = false;
        });
      }
    }
  }

  Widget _buildReactionButton({
    required IconData icon,
    required String label,
    required int count,
    required bool selected,
    required VoidCallback? onPressed,
  }) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 19,
          color: selected
              ? AppColors.primaryNavy
              : AppColors.textSecondary,
        ),
        label: Text(
          '$label $count',
          style: TextStyle(
            color: selected
                ? AppColors.primaryNavy
                : AppColors.textSecondary,
            fontWeight:
                selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected
              ? AppColors.primaryNavy.withOpacity(0.08)
              : Colors.transparent,
          side: BorderSide(
            color: selected
                ? AppColors.primaryNavy
                : AppColors.divider,
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _buildReactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bagaimana menurutmu tentang berita ini?',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildReactionButton(
              icon: _myReaction == 'like'
                  ? Icons.thumb_up
                  : Icons.thumb_up_outlined,
              label: 'Like',
              count: _likeCount,
              selected: _myReaction == 'like',
              onPressed: _isMember && !_isReacting
                  ? () => _setReaction('like')
                  : null,
            ),
            const SizedBox(width: 12),
            _buildReactionButton(
              icon: _myReaction == 'dislike'
                  ? Icons.thumb_down
                  : Icons.thumb_down_outlined,
              label: 'Dislike',
              count: _dislikeCount,
              selected: _myReaction == 'dislike',
              onPressed: _isMember && !_isReacting
                  ? () => _setReaction('dislike')
                  : null,
            ),
          ],
        ),
        if (_isReacting)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: LinearProgressIndicator(),
          ),
        if (!_isMember)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Login sebagai Member untuk memberikan reaksi.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final theme = Theme.of(context);

    final author = item.author?.trim();
    final hasAuthor = author != null && author.isNotEmpty;

    final paragraphs = item.content
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    final sourceInitial = item.source.trim().isNotEmpty
        ? item.source.trim()[0].toUpperCase()
        : 'N';

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: BackButton(
          color: AppColors.textPrimary,
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Bookmark',
            onPressed: !_isMember
                ? null
                : () async {
                    try {
                      if (_bookmarked) {
                        await ApiService.removeBookmark(
                          token: widget.token!,
                          articleId: item.id,
                        );
                      } else {
                        await ApiService.addBookmark(
                          token: widget.token!,
                          articleId: item.id,
                        );
                      }

                      if (!mounted) return;

                      setState(() {
                        _bookmarked = !_bookmarked;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _bookmarked
                                ? 'Berita berhasil disimpan.'
                                : 'Berita dihapus dari bookmark.',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal mengubah bookmark: $e'),
                        ),
                      );
                    }
                  },
            icon: Icon(
              _bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _bookmarked
                  ? AppColors.primaryNavy
                  : AppColors.textPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: AppColors.divider,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
              children: [
                NewsImage(
                  imageUrl: item.imageUrl,
                  aspectRatio: 16 / 10,
                  borderRadius: 2,
                ),

                const SizedBox(height: 16),

                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (item.isBreaking) ...[
                      Text(
                        'Breaking News',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.accentRed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text('•'),
                    ],
                    Text(
                      item.category,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    const Text('•'),
                    Text(
                      item.publishedAt,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Text(
                  item.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceMuted,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        sourceInitial,
                        style: const TextStyle(
                          color: AppColors.primaryNavy,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.source,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (hasAuthor)
                            Text(
                              'Oleh $author',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Divider(
                    height: 1,
                    color: AppColors.divider,
                  ),
                ),

                // Isi berita
                for (int i = 0; i < paragraphs.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == paragraphs.length - 1 ? 0 : 16,
                    ),
                    child: Text(
                      paragraphs[i],
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 15.5,
                        height: 1.7,
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                const Text(
                  'Berita Terkait',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                FutureBuilder<List<NewsItem>>(
                  future: _relatedFuture,
                  builder: (context, snapshot) {
                    final related = snapshot.data ?? const <NewsItem>[];
                    if (related.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      children: [
                        for (int i = 0; i < related.length; i++) ...[
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      NewsDetailPage(item: related[i]),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 3,
                                    height: 42,
                                    color: i == 0
                                        ? AppColors.accentRed
                                        : AppColors.primaryNavy,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          related[i].category,
                                          style: const TextStyle(
                                            color: AppColors.primaryNavy,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          related[i].title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (i < related.length - 1)
                            const Divider(
                              height: 1,
                              color: AppColors.divider,
                            ),
                        ],
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Bagian Like dan Dislike
                if (_isLoadingDetail)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else
                  _buildReactions(),

                const SizedBox(height: 28),

                // Bagian komentar
                const Text(
                  'Komentar',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 14),

                // Form komentar hanya untuk Member
                if (_isMember) ...[
                  TextField(
                    controller: _commentController,
                    maxLength: 1000,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Tulis komentar...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: _isSending ? null : _sendComment,
                      child: _isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Kirim Komentar'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Daftar komentar
                FutureBuilder<List<dynamic>>(
                  future: _commentsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (snapshot.hasError) {
                      return Text(
                        'Gagal memuat komentar: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      );
                    }

                    final comments = snapshot.data ?? [];

                    if (comments.isEmpty) {
                      return const Text('Belum ada komentar.');
                    }

                    return Column(
                      children: comments.map<Widget>((comment) {
                        final commentId = int.tryParse(
                          comment['id'].toString(),
                        );

                        final canDelete =
                            comment['can_delete'] == true &&
                            commentId != null;

                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const CircleAvatar(
                                radius: 17,
                                child: Icon(
                                  Icons.person,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      comment['name'] ?? 'Pengguna',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      comment['comment'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (canDelete)
                                IconButton(
                                  tooltip: 'Hapus komentar',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    _deleteComment(commentId);
                                  },
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
