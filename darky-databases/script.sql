use darky_dev;

INSERT INTO posts (id, date_created, date_modified, post_status, eliminated) VALUES ('692cfc0b09c3ae2378b150e1', NOW(), NOW(), TRUE, FALSE);

INSERT INTO created_post (user_id, post_id) VALUES (2, '692cfc0b09c3ae2378b150e1');

SELECT * FROM users;

SELECT * FROM created_post;

CALL GetPostsOf(2, NULL, 0);