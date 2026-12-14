
<?php

// ======================================
// API BERITA
// ======================================

if ($action === 'articles') {

    // GET: Menampilkan berita
    if ($method === 'GET') {

        // Detail satu berita
        if ($id > 0) {

            $a = article($db, $id);
            $u = currentUser($db, true);

            $a['my_reaction'] = null;
            $a['bookmarked'] = false;

            // Informasi interaksi khusus member yang login
            if ($u && $u['role'] === 'member') {

                $reaction = query(
                    $db,
                    'SELECT reaction_type FROM reactions
                     WHERE user_id = ? AND article_id = ?',
                    [$u['id'], $id]
                )->fetch();

                $a['my_reaction'] = $reaction['reaction_type'] ?? null;

                $a['bookmarked'] = (bool)query(
                    $db,
                    'SELECT 1 FROM bookmarks
                     WHERE user_id = ? AND article_id = ?',
                    [$u['id'], $id]
                )->fetchColumn();
            }

            reply(200, ['data' => $a]);
        }

        // Daftar seluruh berita
        $data = query(
            $db,
            articleSelect() . ' ORDER BY a.id DESC'
        )->fetchAll();

        reply(200, ['data' => $data]);
    }

    // Selain GET, harus Admin
    $u = requireRole($db, 'admin');

    // POST: Tambah berita
    if ($method === 'POST') {

        $f = articleFields($db, input());

        query(
            $db,
            'INSERT INTO articles
             (category_id, author_id, title, content, image_url)
             VALUES (?, ?, ?, ?, ?)',
            [$f[0], $u['id'], $f[1], $f[2], $f[3]]
        );

        reply(201, [
            'message' => 'Berita berhasil ditambahkan',
            'data' => article($db, (int)$db->lastInsertId())
        ]);
    }

    // ID berita wajib ada
    if ($id < 1) {
        reply(422, ['message' => 'ID berita wajib diisi']);
    }

    // Pastikan berita tersedia
    article($db, $id);

    // PUT: Ubah berita
    if ($method === 'PUT') {

        $f = articleFields($db, input());

        query(
            $db,
            'UPDATE articles
             SET category_id = ?, title = ?, content = ?, image_url = ?
             WHERE id = ?',
            [$f[0], $f[1], $f[2], $f[3], $id]
        );

        reply(200, [
            'message' => 'Berita berhasil diperbarui',
            'data' => article($db, $id)
        ]);
    }

    // DELETE: Hapus berita
    if ($method === 'DELETE') {

        query(
            $db,
            'DELETE FROM articles WHERE id = ?',
            [$id]
        );

        reply(200, ['message' => 'Berita berhasil dihapus']);
    }
}


// ======================================
// API KATEGORI
// ======================================

if ($action === 'categories') {

    // GET: Kategori dapat dilihat publik
    if ($method === 'GET') {

        $data = query(
            $db,
            'SELECT * FROM categories ORDER BY name ASC'
        )->fetchAll();

        reply(200, ['data' => $data]);
    }

    // Pengelolaan kategori hanya Admin
    requireRole($db, 'admin');

    // POST dan PUT: Tambah atau ubah kategori
    if ($method === 'POST' || $method === 'PUT') {

        $name = field(input(), 'name');

        if (mb_strlen($name) < 2 || mb_strlen($name) > 60) {
            reply(422, [
                'message' => 'Nama kategori harus 2–60 karakter'
            ]);
        }

        if ($method === 'PUT') {

            if ($id < 1) {
                reply(422, ['message' => 'ID kategori wajib diisi']);
            }

            if (!query(
                $db,
                'SELECT id FROM categories WHERE id = ?',
                [$id]
            )->fetch()) {
                reply(404, ['message' => 'Kategori tidak ditemukan']);
            }
        }

        try {

            if ($method === 'POST') {

                query(
                    $db,
                    'INSERT INTO categories (name) VALUES (?)',
                    [$name]
                );

                reply(201, [
                    'message' => 'Kategori berhasil ditambahkan',
                    'data' => [
                        'id' => (int)$db->lastInsertId(),
                        'name' => $name
                    ]
                ]);

            } else {

                query(
                    $db,
                    'UPDATE categories SET name = ? WHERE id = ?',
                    [$name, $id]
                );

                reply(200, [
                    'message' => 'Kategori berhasil diperbarui'
                ]);
            }

        } catch (PDOException $e) {

            if (($e->errorInfo[1] ?? null) == 1062) {
                reply(409, ['message' => 'Kategori sudah tersedia']);
            }

            throw $e;
        }
    }

    // DELETE: Hapus kategori
    if ($method === 'DELETE') {

        if ($id < 1) {
            reply(422, ['message' => 'ID kategori wajib diisi']);
        }

        try {

            $s = query(
                $db,
                'DELETE FROM categories WHERE id = ?',
                [$id]
            );

        } catch (PDOException $e) {

            // Kategori masih digunakan oleh berita
            if (($e->errorInfo[1] ?? null) == 1451) {
                reply(409, [
                    'message' => 'Kategori masih digunakan oleh berita'
                ]);
            }

            throw $e;
        }

        if (!$s->rowCount()) {
            reply(404, ['message' => 'Kategori tidak ditemukan']);
        }

        reply(200, ['message' => 'Kategori berhasil dihapus']);
    }
}
