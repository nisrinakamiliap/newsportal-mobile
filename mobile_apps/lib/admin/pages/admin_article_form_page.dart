
import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';

class AdminArticleFormPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic>? article;

  const AdminArticleFormPage({
    super.key,
    required this.token,
    this.article,
  });

  @override
  State<AdminArticleFormPage> createState() =>
      _AdminArticleFormPageState();
}

class _AdminArticleFormPageState
    extends State<AdminArticleFormPage> {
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat kategori: $e')),
      );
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan berita: $e')),
      );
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
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Berita' : 'Tambah Berita'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Judul Berita',
                      border: OutlineInputBorder(),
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
                      border: OutlineInputBorder(),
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
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _contentController,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Isi Berita',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Isi berita wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _imageController,
                    decoration: const InputDecoration(
                      labelText: 'URL Gambar (Opsional)',
                      hintText: 'https://contoh.com/gambar.jpg',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: isSaving ? null : saveArticle,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      isSaving ? 'Menyimpan...' : 'Simpan Berita',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
