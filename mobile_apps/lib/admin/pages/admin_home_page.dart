import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import 'admin_articles_page.dart';
import 'admin_categories_page.dart';

class AdminHomePage extends StatefulWidget {
  final String token;

  const AdminHomePage({
    super.key,
    required this.token,
  });

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  late Future<Map<String, dynamic>> statsFuture;

  @override
  void initState() {
    super.initState();
    statsFuture = ApiService.getAdminStats(widget.token);
  }

  void refreshStats() {
    setState(() {
      statsFuture = ApiService.getAdminStats(widget.token);
    });
  }

  Future<void> openArticlesPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminArticlesPage(
          token: widget.token,
        ),
      ),
    );

    if (mounted) {
      refreshStats();
    }
  }

  Future<void> openCategoriesPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminCategoriesPage(
          token: widget.token,
        ),
      ),
    );

    if (mounted) {
      refreshStats();
    }
  }

  Widget statCard(String title, dynamic value, IconData icon) {
    return Card(
      elevation: 1,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.primaryContainer),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 23, color: AppColors.primaryNavy),
            ),
            const SizedBox(height: 14),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget menuCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppColors.surface,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryContainer,
          child: Icon(icon, color: AppColors.primaryNavy),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          description,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.accentRed,
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryNavy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.newspaper_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Dashboard Admin'),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
        actions: [
          IconButton(
            onPressed: refreshStats,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang statistik',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          refreshStats();
          await statsFuture;
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primaryNavy,
                    Color(0xFF3B82F6),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang, Admin!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Berikut ringkasan data NewsHub saat ini.',
                    style: TextStyle(color: Color(0xFFE0ECFF)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            FutureBuilder<Map<String, dynamic>>(
              future: statsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 40,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Gagal mengambil statistik:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: refreshStats,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  );
                }

                final data = snapshot.data!;

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    statCard(
                      'Total Artikel',
                      data['articles'] ?? 0,
                      Icons.article_outlined,
                    ),
                    statCard(
                      'Total Kategori',
                      data['categories'] ?? 0,
                      Icons.category_outlined,
                    ),
                    statCard(
                      'Total Anggota',
                      data['members'] ?? 0,
                      Icons.people_outline,
                    ),
                    statCard(
                      'Total Komentar',
                      data['comments'] ?? 0,
                      Icons.comment_outlined,
                    ),
                    statCard(
                      'Total Reaksi',
                      data['reactions'] ?? 0,
                      Icons.favorite_border,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 28),

            const Text(
              'Pengelolaan Konten',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),

            const SizedBox(height: 12),

            menuCard(
              title: 'Manajemen Berita',
              description: 'Lihat dan kelola berita NewsHub',
              icon: Icons.article_outlined,
              onTap: openArticlesPage,
            ),
            const SizedBox(height: 10),

            menuCard(
              title: 'Manajemen Kategori',
              description: 'Tambah dan kelola kategori berita',
              icon: Icons.category_outlined,
              onTap: openCategoriesPage,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Kembali ke halaman Guest',
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.guestHome,
            (route) => false,
          );
        },
        child: const Icon(Icons.home),
      ),
    );
  }
}
