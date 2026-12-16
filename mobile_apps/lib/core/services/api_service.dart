
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/index.php';

  // ==============================
  // KATEGORI
  // ==============================

  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl?action=categories'),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil kategori');
  }

  static Future<void> addCategory({
    required String token,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=categories'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({'name': name}),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(result['message'] ?? 'Gagal menambahkan kategori');
    }
  }

  static Future<void> updateCategory({
    required String token,
    required int id,
    required String name,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl?action=categories&id=$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({'name': name}),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal memperbarui kategori');
    }
  }

  static Future<void> deleteCategory({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl?action=categories&id=$id'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal menghapus kategori');
    }
  }

  // ==============================
  // STATISTIK ADMIN
  // ==============================
  static Future<Map<String, dynamic>> getAdminStats(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl?action=stats'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    // Debug untuk melihat respons asli dari PHP
    print('STATUS STATS: ${response.statusCode}');
    print('RESPONSE STATS: ${response.body}');

    dynamic result;

    try {
      result = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'Respons statistik bukan JSON: ${response.body}',
      );
    }

    if (response.statusCode == 200) {
      if (result is Map && result['data'] is Map) {
        return Map<String, dynamic>.from(result['data']);
      }

      throw Exception('Format data statistik tidak sesuai');
    }

    throw Exception(
      result is Map
          ? result['message'] ?? 'Gagal mengambil statistik'
          : 'Gagal mengambil statistik',
    );
  }


  // ==============================
  // LOGIN DAN REGISTRASI
  // ==============================

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(result['message'] ?? 'Login gagal');
  }

  static Future<void> logout(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=logout'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    if (response.statusCode != 200) {
      final result = jsonDecode(response.body);
      throw Exception(result['message'] ?? 'Logout gagal');
    }
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=register'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(result['message'] ?? 'Registrasi gagal');
    }
  }

  // ==============================
  // PROFIL
  // ==============================

  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl?action=profile'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(result['message'] ?? 'Gagal mengambil profil');
  }

  static Future<void> updateProfile({
    required String token,
    required String name,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl?action=profile'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({'name': name}),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal memperbarui profil');
    }
  }

  // ==============================
  // BOOKMARK
  // ==============================

  static Future<List<dynamic>> getBookmarks(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl?action=bookmarks'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil berita favorit');
  }

  static Future<void> addBookmark({
    required String token,
    required int articleId,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl?action=bookmarks&id=$articleId'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal menyimpan berita');
    }
  }

  static Future<void> removeBookmark({
    required String token,
    required int articleId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl?action=bookmarks&id=$articleId'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal menghapus berita favorit');
    }
  }

  // ==============================
  // BERITA
  // ==============================
  static Future<Map<String, dynamic>> getArticleDetail(
  int articleId, {
  String? token,
}) async {
  final headers = <String, String>{
    'Accept': 'application/json',
  };

  if (token != null && token.isNotEmpty) {
    headers['X-Auth-Token'] = token;
  }

  final response = await http.get(
    Uri.parse('$baseUrl?action=articles&id=$articleId'),
    headers: headers,
  );

  final result = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return Map<String, dynamic>.from(result['data']);
  }

  throw Exception(result['message'] ?? 'Gagal mengambil detail berita');
}

  static Future<List<dynamic>> getArticles() async {
    final response = await http.get(
      Uri.parse('$baseUrl?action=articles'),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil berita');
  }

  static Future<void> addArticle({
    required String token,
    required int categoryId,
    required String title,
    required String content,
    String imageUrl = '',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=articles'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({
        'category_id': categoryId,
        'title': title,
        'content': content,
        'image_url': imageUrl,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(result['message'] ?? 'Gagal menambahkan berita');
    }
  }

  static Future<void> deleteArticle({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl?action=articles&id=$id'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal menghapus berita');
    }
  }

  static Future<void> updateArticle({
    required String token,
    required int id,
    required int categoryId,
    required String title,
    required String content,
    String imageUrl = '',
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl?action=articles&id=$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({
        'category_id': categoryId,
        'title': title,
        'content': content,
        'image_url': imageUrl,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal memperbarui berita');
    }
  }

  // ==============================
  // KOMENTAR
  // ==============================

  // Token opsional: Guest tetap bisa membaca komentar.
  // Member dan Admin mengirim token agar backend menentukan can_delete.
  static Future<List<dynamic>> getComments(
    int articleId, {
    String? token,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['X-Auth-Token'] = token;
    }

    final response = await http.get(
      Uri.parse('$baseUrl?action=comments&id=$articleId'),
      headers: headers,
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil komentar');
  }

  static Future<void> addComment(
    String token,
    int articleId,
    String comment, {
    int? parentId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=comments&id=$articleId'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({
        'comment': comment,
        if (parentId != null) 'parent_id': parentId,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(result['message'] ?? 'Gagal menambahkan komentar');
    }
  }

  static Future<void> deleteComment({
    required String token,
    required int commentId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl?action=comments&id=$commentId'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal menghapus komentar');
    }
  }

    // ==============================
  // LIKE DAN DISLIKE
  // ==============================

  static Future<void> setReaction({
    required String token,
    required int articleId,
    required String reactionType,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl?action=reactions&id=$articleId'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({
        'reaction_type': reactionType,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        result['message'] ?? 'Gagal menyimpan reaksi',
      );
    }
  }

  // ==============================
  // MODERASI KOMENTAR ADMIN
  // ==============================

  static Future<List<dynamic>> getModerationComments(
    String token,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl?action=moderation'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil komentar');
  }

  static Future<void> deleteModerationComment({
    required String token,
    required int commentId,
  }) async {
    await deleteComment(token: token, commentId: commentId);
  }

  // ==============================
  // KELOLA MEMBER ADMIN
  // ==============================

  static Future<List<dynamic>> getMembers(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl?action=members'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil daftar member');
  }

  static Future<void> deleteMember({
    required String token,
    required int memberId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl?action=members&id=$memberId'),
      headers: {
        'Accept': 'application/json',
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal menghapus member');
    }
  }
}
