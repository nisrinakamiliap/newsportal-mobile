
<?php

// ======================================
// API KOMENTAR
// ======================================

// GET: Melihat komentar berdasarkan ID berita
if ($action === 'comments' && $method === 'GET') {

    article($db, $id);
    $viewer = currentUser($db, true);

    $data = query(
        $db,
        'SELECT
            m.id,
            m.user_id,
            m.article_id,
            m.comment,
            m.created_at,
            u.name
         FROM comments m
         JOIN users u ON u.id = m.user_id
         WHERE m.article_id = ?
         ORDER BY m.id DESC',
        [$id]
    )->fetchAll();

    foreach ($data as &$comment) {
        $comment['can_delete'] = false;

        if ($viewer !== null) {
            $comment['can_delete'] =
                $viewer['role'] === 'admin' ||
                (
                    $viewer['role'] === 'member' &&
                    (int)$comment['user_id'] === (int)$viewer['id']
                );
        }
    }

    unset($comment);

    reply(200, ['data' => $data]);
}


// ======================================
// API REACTIONS
// ======================================

if ($action === 'reactions' && $method === 'PUT') {

    $user = requireRole($db, 'member');

    if ($id < 1) {
        reply(422, ['message' => 'ID berita wajib diisi']);
    }

    article($db, $id);

    $body = input();
    $reaction = field($body, 'reaction_type');

    if (!in_array($reaction, ['like', 'dislike', 'none'], true)) {
        reply(422, ['message' => 'Jenis reaksi tidak valid']);
    }

    if ($reaction === 'none') {
        query(
            $db,
            'DELETE FROM reactions
             WHERE user_id = ? AND article_id = ?',
            [$user['id'], $id]
        );

        reply(200, ['message' => 'Reaksi berhasil dibatalkan']);
    }

    $existing = query(
        $db,
        'SELECT user_id FROM reactions
         WHERE user_id = ? AND article_id = ?',
        [$user['id'], $id]
    )->fetch();

    if ($existing) {
        query(
            $db,
            'UPDATE reactions
             SET reaction_type = ?
             WHERE user_id = ? AND article_id = ?',
            [$reaction, $user['id'], $id]
        );
    } else {
        query(
            $db,
            'INSERT INTO reactions
             (user_id, article_id, reaction_type)
             VALUES (?, ?, ?)',
            [$user['id'], $id, $reaction]
        );
    }

    reply(200, [
        'message' => 'Reaksi berhasil disimpan',
        'data' => ['my_reaction' => $reaction]
    ]);
}


// ======================================
// API BOOKMARK
// ======================================

// GET: Menampilkan daftar bookmark Member
if ($action === 'bookmarks' && $method === 'GET') {

    $user = requireRole($db, 'member');

    $data = query(
        $db,
        articleSelect() . '
        JOIN bookmarks b ON b.article_id = a.id
        WHERE b.user_id = ?
        ORDER BY a.id DESC',
        [$user['id']]
    )->fetchAll();

    reply(200, ['data' => $data]);
}


// PUT: Menambahkan bookmark
if ($action === 'bookmarks' && $method === 'PUT') {

    $user = requireRole($db, 'member');

    if ($id < 1) {
        reply(422, ['message' => 'ID berita wajib diisi']);
    }

    article($db, $id);

    $existing = query(
        $db,
        'SELECT user_id FROM bookmarks
         WHERE user_id = ? AND article_id = ?',
        [$user['id'], $id]
    )->fetch();

    if (!$existing) {
        query(
            $db,
            'INSERT INTO bookmarks (user_id, article_id)
             VALUES (?, ?)',
            [$user['id'], $id]
        );
    }

    reply(200, [
        'message' => 'Berita berhasil ditambahkan ke bookmark'
    ]);
}


// DELETE: Menghapus bookmark
if ($action === 'bookmarks' && $method === 'DELETE') {

    $user = requireRole($db, 'member');

    if ($id < 1) {
        reply(422, ['message' => 'ID berita wajib diisi']);
    }

    query(
        $db,
        'DELETE FROM bookmarks
         WHERE user_id = ? AND article_id = ?',
        [$user['id'], $id]
    );

    reply(200, [
        'message' => 'Bookmark berhasil dihapus'
    ]);
}
