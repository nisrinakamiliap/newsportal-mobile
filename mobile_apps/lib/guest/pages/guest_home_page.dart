import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
import '../../shared/widgets/section_title.dart';
import '../data/dummy_news.dart';

class GuestHomePage extends StatelessWidget {
  const GuestHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                const SectionTitle('Headline'),
                _Headline(item: dummyHeadline),
                const SizedBox(height: 24),
                const SectionTitle('Kategori'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in dummyCategories)
                      ActionChip(label: Text(c), onPressed: () {}),
                  ],
                ),
                const SizedBox(height: 24),
                const SectionTitle('Berita Terbaru'),
                for (final n in dummyLatestNews) ...[
                  _NewsTile(item: n),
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
  const _Headline({required this.item});
  final NewsItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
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
          Text(item.time, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _NewsTile extends StatelessWidget {
  const _NewsTile({required this.item});
  final NewsItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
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
    );
  }
}
