
import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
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
  int _views = 0;
  String? _myReaction;
  int? _currentUserId;
  String? _currentUserRole;
  int? _replyToCommentId;
  String? _replyToUserName;

  final TextEditingController _commentController =
      TextEditingController();

  late Future<List<dynamic>> _commentsFuture;

  bool get _hasToken =>
      widget.token != null && widget.token!.isNotEmpty;

  bool get _isAdmin => _hasToken && _currentUserRole == 'admin';

  bool get _isMember =>
      _hasToken && (_currentUserRole == null || _currentUserRole == 'member');

  @override
  void initState() {
    super.initState();
    _views = widget.item.views;
    _loadComments();
    _loadArticleDetail();
  }

  void _loadComments() {
    _commentsFuture = ApiService.getComments(
      widget.item.id,
      token: widget.token,
    );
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
      final isReply = _replyToCommentId != null;
      await ApiService.addComment(
        widget.token!,
        widget.item.id,
        comment,
        parentId: _replyToCommentId,
      );

      if (!mounted) return;

      _commentController.clear();

      setState(() {
        _replyToCommentId = null;
        _replyToUserName = null;
        _loadComments();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isReply
                ? 'Balasan berhasil dikirim.'
                : 'Komentar berhasil ditambahkan.',
          ),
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
    if (!_isMember) {
      await _promptLogin();
      return;
    }
    if (_isReacting) return;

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
              onPressed: !_isReacting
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
              onPressed: !_isReacting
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
            onPressed: () async {
                    if (!_isMember) {
                      await _promptLogin();
                      return;
                    }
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
                  borderRadius: 12,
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
                  const Icon(
                    Icons.visibility_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  Text(
                    '$_views dibaca',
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

                // Form komentar untuk Member, atau tombol masuk untuk Guest
                if (_isMember) ...[
                  if (_replyToCommentId != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.reply,
                            size: 16,
                            color: AppColors.primaryNavy,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Membalas ${_replyToUserName ?? 'Pengguna'}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _replyToCommentId = null;
                                _replyToUserName = null;
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  TextField(
                    controller: _commentController,
                    maxLength: 1000,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: _replyToUserName != null
                          ? 'Tulis balasan untuk $_replyToUserName...'
                          : 'Tulis komentar...',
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
                          : Text(
                              _replyToCommentId != null
                                  ? 'Kirim Balasan'
                                  : 'Kirim Komentar',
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

                // Daftar komentar (berjenjang: komentar utama & balasannya)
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

                    final childrenMap = <int, List<Map<String, dynamic>>>{};
                    final rootComments = <Map<String, dynamic>>[];

                    for (final raw in comments) {
                      final map = Map<String, dynamic>.from(raw);
                      final parentId = int.tryParse(
                        (map['parent_id'] ?? '').toString(),
                      );
                      if (parentId == null || parentId <= 0) {
                        rootComments.add(map);
                      } else {
                        childrenMap.putIfAbsent(parentId, () => []).add(map);
                      }
                    }

                    List<Widget> buildThread(
                      Map<String, dynamic> comment,
                      int depth,
                    ) {
                      final commentId = int.tryParse(
                        comment['id'].toString(),
                      );
                      final commentUserId = int.tryParse(
                        comment['user_id'].toString(),
                      );
                      final userName =
                          (comment['name'] ?? 'Pengguna').toString();
                      final replyToName =
                          comment['reply_to_name']?.toString();

                      final canDelete =
                          commentId != null &&
                          (comment['can_delete'] == true ||
                              _isAdmin ||
                              (_isMember &&
                                  _currentUserId != null &&
                                  commentUserId == _currentUserId));

                      final leftIndent =
                          depth == 0 ? 0.0 : (depth == 1 ? 26.0 : 48.0);

                      final card = Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(
                          left: leftIndent,
                          bottom: 10,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(10),
                          border: depth > 0
                              ? Border(
                                  left: BorderSide(
                                    color: AppColors.primaryNavy
                                        .withValues(alpha: 0.35),
                                    width: 3,
                                  ),
                                )
                              : null,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: depth > 0 ? 14 : 17,
                              child: Icon(
                                Icons.person,
                                size: depth > 0 ? 16 : 19,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (replyToName != null &&
                                      replyToName.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Membalas @$replyToName',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.primaryNavy,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 5),
                                  Text(
                                    comment['comment'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                    ),
                                  ),
                                  if (commentId != null && !_isAdmin) ...[
                                    const SizedBox(height: 6),
                                    InkWell(
                                      onTap: () {
                                        if (!_isMember) {
                                          _promptLogin();
                                          return;
                                        }
                                        setState(() {
                                          _replyToCommentId = commentId;
                                          _replyToUserName = userName;
                                        });
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.reply,
                                              size: 14,
                                              color: AppColors.primaryNavy,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Balas',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.primaryNavy,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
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

                      final replies = commentId != null
                          ? (childrenMap[commentId] ?? [])
                          : const <Map<String, dynamic>>[];

                      return [
                        card,
                        for (final reply in replies)
                          ...buildThread(reply, depth + 1),
                      ];
                    }

                    final orderedRoots = rootComments.reversed.toList();

                    return Column(
                      children: [
                        for (final root in orderedRoots)
                          ...buildThread(root, 0),
                      ],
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
