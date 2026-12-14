
<?php

// REGISTER
if ($action === 'register' && $method === 'POST') {

    $b = input();

    $name = field($b, 'name');
    $email = strtolower(field($b, 'email'));
    $password = $b['password'] ?? '';

    if (
        mb_strlen($name) < 2 ||
        mb_strlen($name) > 100 ||
        strlen($email) > 190 ||
        !filter_var($email, FILTER_VALIDATE_EMAIL) ||
        !is_string($password) ||
        strlen($password) < 8 ||
        strlen($password) > 72
    ) {
        reply(422, ['message' => 'Data registrasi tidak valid']);
    }

    $hash = password_hash($password, PASSWORD_DEFAULT);

    try {
        query(
            $db,
            'INSERT INTO users (name, email, password_hash, role)
             VALUES (?, ?, ?, ?)',
            [$name, $email, $hash, 'member']
        );
    } catch (PDOException $e) {
        if (($e->errorInfo[1] ?? null) == 1062) {
            reply(409, ['message' => 'Email sudah terdaftar']);
        }

        throw $e;
    }

    reply(201, ['message' => 'Registrasi member berhasil']);
}


// LOGIN
if ($action === 'login' && $method === 'POST') {

    $b = input();

    $email = strtolower(field($b, 'email'));
    $password = $b['password'] ?? '';

    if (!is_string($password)) {
        reply(401, ['message' => 'Email atau password salah']);
    }

    $u = query(
        $db,
        'SELECT id, name, email, password_hash, role
         FROM users
         WHERE email = ?',
        [$email]
    )->fetch();

    if (!$u || !password_verify($password, $u['password_hash'])) {
        reply(401, ['message' => 'Email atau password salah']);
    }

    $token = bin2hex(random_bytes(32));

    query(
        $db,
        'INSERT INTO sessions (token_hash, user_id, expires_at)
         VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 7 DAY))',
        [
            hash('sha256', $token),
            $u['id']
        ]
    );

    unset($u['password_hash']);

    reply(200, [
        'message' => 'Login berhasil',
        'token' => $token,
        'user' => $u
    ]);
}


// LOGOUT
if ($action === 'logout' && $method === 'POST') {

    $u = currentUser($db);

    query(
        $db,
        'DELETE FROM sessions WHERE token_hash = ?',
        [
            hash(
                'sha256',
                $_SERVER['HTTP_X_AUTH_TOKEN']
            )
        ]
    );

    reply(200, ['message' => 'Logout berhasil']);
}


// PROFILE - MELIHAT PROFIL
if ($action === 'profile' && $method === 'GET') {

    reply(200, [
        'data' => currentUser($db)
    ]);
}


// PROFILE - MENGUBAH NAMA
if ($action === 'profile' && $method === 'PUT') {

    $u = currentUser($db);
    $b = input();

    $name = field($b, 'name');

    if (mb_strlen($name) < 2 || mb_strlen($name) > 100) {
        reply(422, ['message' => 'Nama harus 2–100 karakter']);
    }

    query(
        $db,
        'UPDATE users SET name = ? WHERE id = ?',
        [$name, $u['id']]
    );

    reply(200, [
        'message' => 'Profil berhasil diperbarui',
        'data' => [
            'id' => $u['id'],
            'name' => $name,
            'email' => $u['email'],
            'role' => $u['role']
        ]
    ]);
}
