
import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';

class MemberProfilePage extends StatefulWidget {
  final String token;

  const MemberProfilePage({
    super.key,
    required this.token,
  });

  @override
  State<MemberProfilePage> createState() => _MemberProfilePageState();
}

class _MemberProfilePageState extends State<MemberProfilePage> {
  Map<String, dynamic>? profile;
  bool isLoading = true;
  bool isSaving = false;

  final nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final data = await ApiService.getProfile(widget.token);

      if (!mounted) return;

      setState(() {
        profile = data;
        nameController.text = data['name']?.toString() ?? '';
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil profil: $e')),
      );
    }
  }

  Future<void> saveProfile() async {
    final name = nameController.text.trim();

    if (name.length < 2 || name.length > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama harus terdiri dari 2–100 karakter'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      await ApiService.updateProfile(
        token: widget.token,
        name: name,
      );

      if (!mounted) return;

      setState(() {
        profile!['name'] = name;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui profil: $e')),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Member'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : profile == null
              ? Center(
                  child: ElevatedButton(
                    onPressed: loadProfile,
                    child: const Text('Coba Lagi'),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const CircleAvatar(
                      radius: 45,
                      child: Icon(Icons.person, size: 45),
                    ),
                    const SizedBox(height: 24),
                    const Text('Nama Lengkap'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Masukkan nama lengkap',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('Email'),
                    const SizedBox(height: 8),
                    TextField(
                      readOnly: true,
                      controller: TextEditingController(
                        text: profile!['email']?.toString() ?? '',
                      ),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('Role'),
                    const SizedBox(height: 8),
                    TextField(
                      readOnly: true,
                      controller: TextEditingController(
                        text: profile!['role']?.toString() ?? '',
                      ),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: isSaving ? null : saveProfile,
                      child: isSaving
                          ? const CircularProgressIndicator()
                          : const Text('Simpan Perubahan'),
                    ),
                  ],
                ),
    );
  }
}
