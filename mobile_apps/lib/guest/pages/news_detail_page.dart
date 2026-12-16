import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_image.dart';
import '../../shared/widgets/news_portal_logo.dart';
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
  int _views = 0;
  String? _myReaction;
  int? _currentUserId;
  String? _currentUserRole;

  final TextEditingController _commentController = TextEditingController();

  late Future<List<dynamic>> _commentsFuture;
  late Future<List<NewsItem>> _relatedFuture;

  bool get _hasToken => widget.token != null && widget.token!.isNotEmpty;

  bool get _isAdmin => _hasToken && _currentUserRole == 'admin';

  bool get _isMember =>
      _hasToken && (_currentUserRole == null || _currentUserRole == 'member');

  @override
  void initState() {
    super.initState();
    _views = widget.item.views;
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
          source: 'NewsPortal',
          views: int.tryParse((item['views'] ?? 0).toString()) ?? 0,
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
            item.category.toLowerCase() == widget.item.category.toLowerCase())
        .take(3)
        .toList();
  }

  void _loadComments() {
    _commentsFuture = ApiService.getComments(
      widget.item.id,
      token: widget.token,
    ).catchError((_) => <dynamic>[]);
  }

  Future<void> _loadArticleDetail() async {
    try {
      Map<String, dynamic>? profile;
      if (_hasToken) {
        try {
          profile = await ApiService.getProfile(widget.token!);
        } catch (_) {}
      }

      final data = await ApiService.getArticleDetail(
        widget.item.id,
        token: widget.token,
      );

      if (!mounted) return;

      setState(() {
        if (profile != null) {
          _currentUserId = int.tryParse(profile['id'].toString());
          _currentUserRole = profile['role']?.toString();
        }

        _likeCount = int.tryParse(
              (data['likes'] ?? data['like_count'] ?? 0).toString(),
            ) ??
            0;

        _dislikeCount = int.tryParse(
              (data['dislikes'] ?? data['dislike_count'] ?? 0).toString(),
            ) ??
            0;
        _views = int.tryParse((data['views'] ?? _views).toString()) ?? _views;
        _myReaction = data['my_reaction']?.toString();
        if (_myReaction == 'null') {
          _myReaction = null;
        }
        _bookmarked = data['bookmarked'] == true ||
            data['bookmarked'].toString() == '1';
        _isLoadingDetail = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
      });
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _shareArticle() async {
    final shareText = '${widget.item.title} — ${widget.item.source}\n'
        '${widget.item.summary}';
    await Clipboard.setData(ClipboardData(text: shareText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ringkasan berita disalin ke papan klip.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _toggleBookmark() async {
    if (!_isMember) {
      await _promptLogin();
      return;
    }

    try {
      if (_bookmarked) {
        await ApiService.removeBookmark(
          token: widget.token!,
          articleId: widget.item.id,
        );
      } else {
        await ApiService.addBookmark(
          token: widget.token!,
          articleId: widget.item.id,
        );
      }

      if (!mounted) return;

      setState(() => _bookmarked = !_bookmarked);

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
        SnackBar(content: Text('Gagal mengubah bookmark: $e')),
      );
    }
  }

  Future<void> _sendComment() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty || !_isMember) return;

    setState(() => _isSending = true);

    try {
      await ApiService.addComment(
        widget.token!,
        widget.item.id,
        comment,
      );

      if (!mounted) return;

      _commentController.clear();
      setState(_loadComments);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Komentar berhasil ditambahkan.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan komentar: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<void> _promptLogin() async {
    if (_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Interaksi hanya tersedia untuk member.'),
        ),
      );
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Gabung dengan NewsHub'),
        content: const Text(
          'Masuk atau daftar untuk berinteraksi dengan berita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Masuk / Daftar'),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      Navigator.pushNamed(context, AppRoutes.login);
    }
  }

  Future<void> _deleteComment(int commentId) async {
    if (!_hasToken) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus komentar?'),
        content: const Text('Komentar Anda akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await ApiService.deleteComment(
        token: widget.token!,
        commentId: commentId,
      );

      if (!mounted) return;

      setState(_loadComments);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Komentar berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus komentar: $e')),
      );
    }
  }

  Future<void> _setReaction(String reaction) async {
    if (!_isMember) {
      await _promptLogin();
      return;
    }
    if (_isReacting) return;

    final newReaction = _myReaction == reaction ? 'none' : reaction;
    setState(() => _isReacting = true);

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
        SnackBar(content: Text('Gagal menyimpan reaksi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isReacting = false);
      }
    }
  }

  Widget _buildSectionSubheading(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 17,
          decoration: BoxDecoration(
            color: AppColors.primaryRed,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17.5,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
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
          size: 18,
          color: selected ? AppColors.primaryRed : AppColors.textSecondary,
        ),
        label: Text(
          '$label ($count)',
          style: TextStyle(
            color: selected ? AppColors.primaryRed : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 13,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor:
              selected ? AppColors.accentRedSoft : Colors.transparent,
          side: BorderSide(
            color: selected ? AppColors.primaryRed : AppColors.border,
          ),
          padding: const EdgeInsets.symmetric(vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildReactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionSubheading('Tanggapan Pembaca'),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildReactionButton(
              icon: _myReaction == 'like'
                  ? Icons.thumb_up
                  : Icons.thumb_up_outlined,
              label: 'Suka',
              count: _likeCount,
              selected: _myReaction == 'like',
              onPressed: !_isReacting
                  ? () => _setReaction('like')
                  : null,
            ),
            const SizedBox(width: 12),
            _buildReactionButton(
              icon: _myReaction == 'dislike'
                  ? Icons.thumb_down
                  : Icons.thumb_down_outlined,
              label: 'Tidak Suka',
              count: _dislikeCount,
              selected: _myReaction == 'dislike',
              onPressed: !_isReacting
                  ? () => _setReaction('dislike')
                  : null,
            ),
          ],
        ),
        if (_isReacting)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: LinearProgressIndicator(color: AppColors.primaryRed),
          ),
        if (!_isMember)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Masuk sebagai Member untuk memberikan tanggapan atau komentar.',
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        leading: BackButton(
          color: Colors.white,
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 0,
        title: const NewsPortalLogo(
          fontSize: 18.5,
          iconSize: 22,
          onRedHeader: true,
        ),
        actions: [
          IconButton(
            tooltip: 'Simpan berita',
            onPressed: _toggleBookmark,
            icon: Icon(
              _bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          IconButton(
            tooltip: 'Bagikan berita',
            onPressed: _shareArticle,
            icon: const Icon(
              Icons.share_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 36),
              children: [
                NewsImage(
                  imageUrl: item.imageUrl,
                  category: item.category,
                  aspectRatio: 16 / 10,
                  borderRadius: 0,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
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
                    if (item.isBreaking)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.dark,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'BREAKING',
                          style: TextStyle(
                            color: AppColors.accentYellow,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    Text(
                      item.publishedAt,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const Text(
                      '•',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.visibility_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$_views dibaca',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  item.title,
                  style: AppTheme.boldHeadline(
                    fontSize: 23.5,
                    height: 1.22,
                    letterSpacing: -0.45,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.dark,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          sourceInitial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (hasAuthor)
                              Text(
                                'Oleh $author',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                ),
                const SizedBox(height: 20),
                if (paragraphs.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: paragraphs.length > 1 ? 18 : 0,
                    ),
                    child: Text(
                      paragraphs.first,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        height: 1.74,
                      ),
                    ),
                  ),
                if (paragraphs.length > 1) ...[
                  const Text(
                    'Laporan Selengkapnya',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (int i = 1; i < paragraphs.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == paragraphs.length - 1 ? 0 : 16,
                      ),
                      child: Text(
                        paragraphs[i],
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          height: 1.74,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 28),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 20),
                if (_isLoadingDetail)
                  const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryRed,
                    ),
                  )
                else
                  _buildReactions(),
                const SizedBox(height: 24),
                FutureBuilder<List<NewsItem>>(
                  future: _relatedFuture,
                  builder: (context, snapshot) {
                    final related = snapshot.data ?? const <NewsItem>[];
                    if (related.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 18),
                        _buildSectionSubheading('Berita Terkait'),
                        const SizedBox(height: 10),
                        for (int i = 0; i < related.length; i++) ...[
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => NewsDetailPage(
                                    item: related[i],
                                    token: widget.token,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  NewsImage(
                                    imageUrl: related[i].imageUrl,
                                    category: related[i].category,
                                    width: 82,
                                    height: 62,
                                    borderRadius: 6,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          related[i].category.toUpperCase(),
                                          style: const TextStyle(
                                            color: AppColors.primaryRed,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          related[i].title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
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
                            const Divider(height: 1, color: AppColors.border),
                        ],
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 18),
                _buildSectionSubheading('Komentar'),
                const SizedBox(height: 12),
                if (_isMember) ...[
                  TextField(
                    controller: _commentController,
                    maxLength: 1000,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Tulis komentar Anda...',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 160,
                      child: FilledButton(
                        onPressed: _isSending ? null : _sendComment,
                        child: _isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Kirim Komentar'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else if (!_isAdmin) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _promptLogin,
                      icon: const Icon(Icons.login),
                      label: const Text('Masuk untuk berkomentar'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                FutureBuilder<List<dynamic>>(
                  future: _commentsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryRed,
                          ),
                        ),
                      );
                    }

                    final comments = snapshot.data ?? [];
                    if (comments.isEmpty) {
                      return const Text(
                        'Belum ada komentar pada berita ini.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      );
                    }

                    return Column(
                      children: comments.map<Widget>((comment) {
                        final commentId = int.tryParse(
                          comment['id'].toString(),
                        );
                        final commentUserId = int.tryParse(
                          comment['user_id'].toString(),
                        );

                        final canDelete = commentId != null &&
                            (comment['can_delete'] == true ||
                                _isAdmin ||
                                (_isMember &&
                                    _currentUserId != null &&
                                    commentUserId == _currentUserId));

                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const CircleAvatar(
                                radius: 15,
                                backgroundColor: AppColors.dark,
                                child: Icon(
                                  Icons.person_outline,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      comment['name']?.toString() ?? 'Pengguna',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      comment['comment']?.toString() ?? '',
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
                                    color: AppColors.primaryRed,
                                    size: 20,
                                  ),
                                  onPressed: () => _deleteComment(commentId),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
