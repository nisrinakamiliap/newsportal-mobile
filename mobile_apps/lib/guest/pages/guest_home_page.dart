import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
import '../../shared/widgets/section_title.dart';
import '../data/dummy_news.dart';
import 'news_detail_page.dart';

class GuestHomePage extends StatefulWidget {
  const GuestHomePage({super.key});

  @override
  State<GuestHomePage> createState() => _GuestHomePageState();
}

class _GuestHomePageState extends State<GuestHomePage> {
  String _selectedCategory = allCategoryLabel;

  bool get _isAll => _selectedCategory == allCategoryLabel;

  void _openDetail(NewsItem item) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => NewsDetailPage(item: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showHeadline = _isAll || dummyHeadline.category == _selectedCategory;
    final latest = dummyLatestNews
        .where((n) => _isAll || n.category == _selectedCategory)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('NewsPortal'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              child: const Text('Login'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const SectionTitle('Kategori'),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final c in [allCategoryLabel, ...dummyCategories])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: _selectedCategory == c,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = c),
                          ),
                        ),
                    ],
                  ),
                ),
                if (showHeadline) ...[
                  const SizedBox(height: 16),
                  const SectionTitle('Headline'),
                  _Headline(
                    item: dummyHeadline,
                    onTap: () => _openDetail(dummyHeadline),
                  ),
                ],
                const SizedBox(height: 24),
                const SectionTitle('Berita Terbaru'),
                if (latest.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      showHeadline
                          ? 'Belum ada berita terbaru lainnya di kategori ini.'
                          : 'Belum ada berita pada kategori $_selectedCategory.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                for (final n in latest) ...[
                  _NewsTile(item: n, onTap: () => _openDetail(n)),
                  const Divider(),
                ],
                const SizedBox(height: 8),
                Text(
                  'Data berita masih berupa dummy.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.item, required this.onTap});
  final NewsItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.category.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
              const SizedBox(height: 8),
              Text(
                item.summary,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
              const SizedBox(height: 12),
              Text(
                item.time,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewsTile extends StatelessWidget {
  const _NewsTile({required this.item, required this.onTap});
  final NewsItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.category} • ${item.time}',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 4),
            Text(item.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(item.summary, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
