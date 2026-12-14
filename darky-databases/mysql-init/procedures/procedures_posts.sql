-- inserta la referencia al post en mysql
DROP PROCEDURE IF EXISTS CreatePost;
DELIMITER //

CREATE PROCEDURE CreatePost(
    IN p_post_id VARCHAR(24),
    IN p_user_id INT
)
BEGIN
    DECLARE exit HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    INSERT INTO posts (id, date_created, date_modified, post_status, eliminated)
    VALUES (p_post_id, NOW(), NOW(), TRUE, FALSE);

    INSERT INTO created_post (user_id, post_id)
    VALUES (p_user_id, p_post_id);

    COMMIT;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- funcion para "borrar" un post
DROP PROCEDURE IF EXISTS SoftDeletePost;
DELIMITER //

CREATE PROCEDURE SoftDeletePost(
    IN p_post_id VARCHAR(24)
)
BEGIN
    
    UPDATE posts
    SET 
        eliminated = TRUE,
        post_status = FALSE, 
        date_modified = NOW()
    WHERE id = p_post_id;
    
    SELECT ROW_COUNT() AS updated;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- Borra un post
-- DROP PROCEDURE IF EXISTS RealPostEmergencyDeletePost;
-- DELIMITER //
--
-- CREATE PROCEDURE RealPostEmergencyDeletePost(
--    IN p_post_id VARCHAR(24)
--)
--BEGIN
--    
--    DELETE FROM posts WHERE id = p_post_id;
--    
--END //
--
--DELIMITER ;
--


-- ----------------------------------------------------------------------------
-- obtener los posts de un usuario 
DROP PROCEDURE IF EXISTS GetPostsOf;
DELIMITER //

CREATE PROCEDURE GetPostsOf(
    IN p_author_id INT, 
    IN p_from_date DATETIME,
    IN p_offset INT
)
BEGIN
    
    SELECT 
        P.id AS post_id,
        P.date_created
        
    FROM created_post AS C
    INNER JOIN posts AS P ON C.post_id = P.id
    WHERE C.user_id = p_author_id
      AND P.post_status = TRUE 
      AND P.eliminated = FALSE 
      AND (p_from_date IS NULL OR P.date_created >= p_from_date)
    ORDER BY P.date_created DESC
    LIMIT 20 OFFSET p_offset;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- obtener los posts en base a un tag
DROP PROCEDURE IF EXISTS GetPostsByTag;
DELIMITER //

CREATE PROCEDURE GetPostsByTag(
    IN p_tag_title VARCHAR(100),
    IN p_from_date DATETIME,
    IN p_offset INT
)
BEGIN
    SELECT 
        P.id AS post_id,
        P.date_created,
        P.date_modified,
        P.post_status, 
        P.eliminated
    FROM posts AS P
    INNER JOIN tag_post AS TP ON P.id = TP.post_id
    INNER JOIN tags AS T ON TP.tag_id = T.id
    WHERE T.title = p_tag_title
      AND P.eliminated = FALSE 
      AND (p_from_date IS NULL OR P.date_created >= p_from_date)
    ORDER BY P.date_created DESC
    LIMIT 20 OFFSET p_offset;
END //

DELIMITER ;

-- -----------------------------------------------------------

DROP PROCEDURE IF EXISTS GetRecentPosts;
DELIMITER //

CREATE PROCEDURE GetRecentPosts(
    IN ofs INT
)
BEGIN
    DECLARE offset_val INT;
    
    SET offset_val = ofs * 10;

    SELECT id
    FROM posts
    WHERE post_status = TRUE 
      AND eliminated = FALSE
    ORDER BY date_created DESC
    LIMIT 10 OFFSET offset_val;
END //

DELIMITER ;