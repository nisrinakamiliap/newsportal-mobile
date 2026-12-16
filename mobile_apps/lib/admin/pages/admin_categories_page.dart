import 'package:flutter/material.dart';

import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/news_portal_logo.dart';

class AdminCategoriesPage extends StatefulWidget {
  final String token;

  const AdminCategoriesPage({
    super.key,
    required this.token,
  });

  @override
  State<AdminCategoriesPage> createState() =>
      _AdminCategoriesPageState();
}

class _AdminCategoriesPageState
    extends State<AdminCategoriesPage> {
  late Future<List<dynamic>> categoriesFuture;

  @override
  void initState() {
    super.initState();
    categoriesFuture = ApiService.getCategories();
  }

  void refreshCategories() {
    setState(() {
      categoriesFuture = ApiService.getCategories();
    });
  }

  Future<void> showCategoryForm({
    Map<String, dynamic>? category,
  }) async {
    final controller = TextEditingController(
      text: category?['name']?.toString() ?? '',
    );

    final isEdit = category != null;

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isEdit ? 'Edit Kategori' : 'Tambah Kategori',
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama Kategori',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                controller.text.trim(),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    try {
      if (isEdit) {
        await ApiService.updateCategory(
          token: widget.token,
          id: int.parse(category['id'].toString()),
          name: name,
        );
      } else {
        await ApiService.addCategory(
          token: widget.token,
          name: name,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Kategori berhasil diperbarui'
                : 'Kategori berhasil ditambahkan',
          ),
        ),
      );

      refreshCategories();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan kategori: $e'),
        ),
      );
    }
  }

  Future<void> deleteCategory(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: const Text(
          'Yakin ingin menghapus kategori ini?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteCategory(
        token: widget.token,
        id: id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori berhasil dihapus'),
        ),
      );

      refreshCategories();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus kategori: $e'),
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
            Flexible(child: Text('Manajemen Kategori')),
          ],
        ),
        actions: [
          IconButton(
            onPressed: refreshCategories,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kategori'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Gagal memuat kategori: ${snapshot.error}',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: refreshCategories,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final categories = snapshot.data ?? [];

          if (categories.isEmpty) {
            return const Center(
              child: Text('Belum ada kategori.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              16, 16, 16, 90,
            ),
            itemCount: categories.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final category =
                  Map<String, dynamic>.from(
                categories[index],
              );

              final id = int.tryParse(
                category['id'].toString(),
              );

              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.category_outlined),
                  ),
                  title: Text(
                    category['name']?.toString() ??
                        'Tanpa nama',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit kategori',
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () =>
                            showCategoryForm(
                          category: category,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus kategori',
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          if (id != null) {
                            deleteCategory(id);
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
