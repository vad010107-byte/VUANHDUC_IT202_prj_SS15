CREATE DATABASE MiniSocial;
USE MiniSocial;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE,
    password VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT,
    like_count INT DEFAULT 0,
    comment_count INT DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    user_id INT,
    content TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE likes (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    post_id INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

CREATE TABLE friends (
    friendship_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    friend_id INT,
    status VARCHAR(20),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (friend_id) REFERENCES users(user_id)
);

DELIMITER //

CREATE TRIGGER like_them
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
    UPDATE posts
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END//

CREATE TRIGGER unlike_bot
AFTER DELETE ON likes
FOR EACH ROW
BEGIN
    UPDATE posts
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
END//

CREATE TRIGGER comment_them
AFTER INSERT ON comments
FOR EACH ROW
BEGIN
    UPDATE posts
    SET comment_count = comment_count + 1
    WHERE post_id = NEW.post_id;
END//

CREATE TRIGGER comment_xoa
AFTER DELETE ON comments
FOR EACH ROW
BEGIN
    UPDATE posts
    SET comment_count = comment_count - 1
    WHERE post_id = OLD.post_id;
END//

CREATE PROCEDURE dang_ky(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(100),
    IN p_email VARCHAR(100)
)
BEGIN
    INSERT INTO users(username,password,email)
    VALUES(p_username,p_password,p_email);
END//

CREATE PROCEDURE dang_bai(
    IN p_user_id INT,
    IN p_content TEXT
)
BEGIN
    INSERT INTO posts(user_id,content)
    VALUES(p_user_id,p_content);
END//

CREATE PROCEDURE gui_loi_moi(
    IN p_user INT,
    IN p_friend INT
)
BEGIN
    INSERT INTO friends(user_id,friend_id,status)
    VALUES(p_user,p_friend,'pending');
END//

CREATE PROCEDURE chap_nhan_ban(
    IN p_user INT,
    IN p_friend INT
)
BEGIN
    UPDATE friends
    SET status='accepted'
    WHERE user_id=p_user AND friend_id=p_friend;
END//

CREATE PROCEDURE xoa_user(
    IN p_user INT
)
BEGIN
    START TRANSACTION;

    DELETE FROM likes
    WHERE user_id=p_user;

    DELETE FROM comments
    WHERE user_id=p_user;

    DELETE FROM friends
    WHERE user_id=p_user OR friend_id=p_user;

    DELETE FROM posts
    WHERE user_id=p_user;

    DELETE FROM users
    WHERE user_id=p_user;

    COMMIT;
END//

DELIMITER ;

CREATE VIEW thong_tin_user AS
SELECT user_id, username, email, created_at
FROM users;

CREATE VIEW bao_cao AS
SELECT 
    u.user_id,
    u.username,
    COUNT(DISTINCT p.post_id) AS so_bai_viet,
    SUM(p.like_count) AS tong_like,
    SUM(p.comment_count) AS tong_comment
FROM users u
LEFT JOIN posts p ON u.user_id = p.user_id
GROUP BY u.user_id;

ALTER TABLE posts
ADD FULLTEXT(content);