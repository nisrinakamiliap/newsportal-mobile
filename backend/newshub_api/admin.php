
<?php

// ======================================
// STATISTIK DASHBOARD ADMIN
// ======================================

if ($action === 'stats' && $method === 'GET') {

    requireRole($db, 'admin');

    $data = [];

    foreach (['articles', 'categories', 'comments', 'reactions'] as $table) {
        $data[$table] = (int) query(
            $db,
            "SELECT COUNT(*) FROM $table"
        )->fetchColumn();
    }

    $data['members'] = (int) query(
        $db,
        "SELECT COUNT(*) FROM users WHERE role = 'member'"
    )->fetchColumn();

    reply(200, ['data' => $data]);
}


// ======================================
// MODERASI KOMENTAR
// ======================================

if ($action === 'moderation') {

    requireRole($db, 'admin');

    // GET: Mengambil seluruh komentar
    if ($method === 'GET') {

        $data = query(
            $db,
            'SELECT
                m.id,
                m.user_id,
                m.article_id,
                m.comment,
                m.created_at,
                u.name,
                a.title
             FROM comments m
             JOIN users u ON u.id = m.user_id
             JOIN articles a ON a.id = m.article_id
             ORDER BY m.id DESC'
        )->fetchAll();

        reply(200, ['data' => $data]);
    }

    // DELETE: Menghapus komentar oleh Admin
    if ($method === 'DELETE') {

        if ($id < 1) {
            reply(422, ['message' => 'ID komentar wajib diisi']);
        }

        $comment = query(
            $db,
            'SELECT id FROM comments WHERE id = ?',
            [$id]
        )->fetch();

        if (!$comment) {
            reply(404, ['message' => 'Komentar tidak ditemukan']);
        }

        query(
            $db,
            'DELETE FROM comments WHERE id = ?',
            [$id]
        );

        reply(200, ['message' => 'Komentar berhasil dihapus']);
    }
}


// ======================================
// PENGELOLAAN MEMBER
// ======================================

if ($action === 'members') {

    requireRole($db, 'admin');

    // GET: Melihat daftar Member
    if ($method === 'GET') {

        $data = query(
            $db,
            "SELECT id, name, email, created_at
             FROM users
             WHERE role = 'member'
             ORDER BY id DESC"
        )->fetchAll();

        reply(200, ['data' => $data]);
    }

    // DELETE: Menghapus akun Member
    if ($method === 'DELETE') {

        if ($id < 1) {
            reply(422, ['message' => 'ID member wajib diisi']);
        }

        $s = query(
            $db,
            "DELETE FROM users
             WHERE id = ? AND role = 'member'",
            [$id]
        );

        if (!$s->rowCount()) {
            reply(404, ['message' => 'Member tidak ditemukan']);
        }

        reply(200, ['message' => 'Member berhasil dihapus']);
    }
}
