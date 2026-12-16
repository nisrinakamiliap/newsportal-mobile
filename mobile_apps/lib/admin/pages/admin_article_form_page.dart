import 'package:flutter/material.dart';

import '../../core/services/api_service.dart';
import '../../core/theme/app_theme.dart';

class AdminArticleFormPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic>? article;

  const AdminArticleFormPage({super.key, required this.token, this.article});

  @override
  State<AdminArticleFormPage> createState() => _AdminArticleFormPageState();
}

class _AdminArticleFormPageState extends State<AdminArticleFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _imageController = TextEditingController();

  List<dynamic> categories = [];
  int? selectedCategory;
  bool isLoading = true;
  bool isSaving = false;

  bool get isEditing => widget.article != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final article = widget.article!;
      _titleController.text = article['title']?.toString() ?? '';
      _contentController.text = article['content']?.toString() ?? '';
      _imageController.text = article['image_url']?.toString() ?? '';
    }

    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      final result = await ApiService.getCategories();

      if (!mounted) return;

      setState(() {
        categories = result;

        if (isEditing) {
          final currentId = int.tryParse(
            widget.article!['category_id'].toString(),
          );

          if (categories.any(
            (item) => int.tryParse(item['id'].toString()) == currentId,
          )) {
            selectedCategory = currentId;
          }
        }

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat kategori: $e')));
    }
  }

  Future<void> saveArticle() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori berita terlebih dahulu')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      if (isEditing) {
        await ApiService.updateArticle(
          token: widget.token,
          id: int.parse(widget.article!['id'].toString()),
          categoryId: selectedCategory!,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          imageUrl: _imageController.text.trim(),
        );
      } else {
        await ApiService.addArticle(
          token: widget.token,
          categoryId: selectedCategory!,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          imageUrl: _imageController.text.trim(),
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Berita berhasil diperbarui'
                : 'Berita berhasil ditambahkan',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan berita: $e')));
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _imageController.dispose();
    super.dispose();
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
            Flexible(child: Text(isEditing ? 'Edit Berita' : 'Tambah Berita')),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Berita',
                          style: TextStyle(
                            color: AppColors.primaryNavy,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Lengkapi detail berita sebelum menyimpannya.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _titleController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Judul Berita',
                            hintText: 'Masukkan judul berita',
                            prefixIcon: Icon(Icons.title_rounded),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Judul berita wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<int>(
                          value: selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: categories.map((category) {
                            return DropdownMenuItem<int>(
                              value: int.parse(category['id'].toString()),
                              child: Text(category['name'].toString()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => selectedCategory = value);
                          },
                          validator: (value) =>
                              value == null ? 'Pilih kategori' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _contentController,
                          maxLines: 8,
                          decoration: const InputDecoration(
                            labelText: 'Isi Berita',
                            hintText: 'Tulis isi berita di sini...',
                            alignLabelWithHint: true,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 112),
                              child: Icon(Icons.article_outlined),
                            ),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Isi berita wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _imageController,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'URL Gambar (Opsional)',
                            hintText: 'https://contoh.com/gambar.jpg',
                            prefixIcon: Icon(Icons.image_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isSaving ? null : saveArticle,
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(isSaving ? 'Menyimpan...' : 'Simpan Berita'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
