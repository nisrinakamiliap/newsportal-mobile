<?php
if($action==='comments') {
    if($method==='GET') {
        article($db,$id);
        $sql='SELECT m.*,u.name,p.name AS reply_to_name FROM comments m JOIN users u ON m.user_id=u.id LEFT JOIN comments pm ON pm.id=m.parent_id LEFT JOIN users p ON p.id=pm.user_id WHERE m.article_id=? ORDER BY m.id ASC';
        reply(200,['data'=>query($db,$sql,[$id])->fetchAll()]);
    }
    if($method==='POST') {
        $u=requireRole($db,'member'); article($db,$id); $b=input(); $text=field($b,'comment');
        $parentId=isset($b['parent_id']) && (int)$b['parent_id']>0 ? (int)$b['parent_id'] : null;
        if(mb_strlen($text)<1 || mb_strlen($text)>1000) reply(422,['message'=>'Komentar 1–1000 karakter']);
        if($parentId!==null && !query($db,'SELECT id FROM comments WHERE id=? AND article_id=?',[$parentId,$id])->fetch()) {
            reply(404,['message'=>'Komentar yang dibalas tidak ditemukan']);
        }
        query($db,'INSERT INTO comments(user_id,article_id,parent_id,comment) VALUES(?,?,?,?)',[$u['id'],$id,$parentId,$text]);
        reply(201,['message'=>$parentId!==null?'Balasan dikirim':'Komentar dikirim']);
    }
    if($method==='DELETE') {
        // ID di sini adalah ID komentar, bukan ID artikel.
        $u=currentUser($db); $m=query($db,'SELECT user_id FROM comments WHERE id=?',[$id])->fetch();
        if(!$m) reply(404,['message'=>'Komentar tidak ditemukan']);
        if($u['role']!=='admin' && (int)$u['id']!==(int)$m['user_id']) reply(403,['message'=>'Bukan komentar Anda']);
        query($db,'DELETE FROM comments WHERE id=?',[$id]); reply(200,['message'=>'Komentar dihapus']);
    }
}
if($action==='reactions' && $method==='PUT') {
    $u=requireRole($db,'member'); article($db,$id); $type=field(input(),'reaction_type');
    if(!in_array($type,['like','dislike','none'],true)) reply(422,['message'=>'Reaksi tidak valid']);
    if($type==='none') query($db,'DELETE FROM reactions WHERE user_id=? AND article_id=?',[$u['id'],$id]);
    else query($db,'INSERT INTO reactions(user_id,article_id,reaction_type) VALUES(?,?,?) ON DUPLICATE KEY UPDATE reaction_type=?',[$u['id'],$id,$type,$type]);
    reply(200,['message'=>'Reaksi diperbarui']);
}
if($action==='bookmarks') {
    $u=requireRole($db,'member');
    if($method==='GET') reply(200,['data'=>query($db,articleSelect().' JOIN bookmarks b ON b.article_id=a.id WHERE b.user_id=? ORDER BY a.id DESC',[$u['id']])->fetchAll()]);
    article($db,$id);
    if($method==='PUT') {query($db,'INSERT IGNORE INTO bookmarks(user_id,article_id) VALUES(?,?)',[$u['id'],$id]); reply(200,['message'=>'Berita disimpan']);}
    if($method==='DELETE') {query($db,'DELETE FROM bookmarks WHERE user_id=? AND article_id=?',[$u['id'],$id]); reply(200,['message'=>'Bookmark dihapus']);}
}
