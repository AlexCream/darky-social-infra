-- obtener o crear tag
DROP FUNCTION IF EXISTS GetOrCreateTag;
DELIMITER //

CREATE FUNCTION GetOrCreateTag(
    p_tag_title VARCHAR(100)
)
RETURNS INT
DETERMINISTIC
BEGIN
    INSERT INTO tags (title)
    VALUES (p_tag_title)
    ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
    RETURN LAST_INSERT_ID();
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- relacionar tag a post
DROP PROCEDURE IF EXISTS LinkTagToPost;
DELIMITER //

CREATE PROCEDURE LinkTagToPost(
    IN p_tag_id INT,
    IN p_post_id VARCHAR(24)
)
BEGIN
    INSERT IGNORE INTO tag_post (tag_id, post_id) 
    VALUES (p_tag_id, p_post_id);
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- obtener tags de un post especifico
DROP PROCEDURE IF EXISTS GetTagsForPost;
DELIMITER //

CREATE PROCEDURE GetTagsForPost(
    IN p_post_id VARCHAR(24)
)
BEGIN
    SELECT 
        T.title
    FROM tags AS T
    INNER JOIN tag_post AS TP ON T.id = TP.tag_id
    WHERE TP.post_id = p_post_id;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- obtener varios tags
DROP PROCEDURE IF EXISTS GetTagCloud;
DELIMITER //

CREATE PROCEDURE GetTagCloud(
    IN p_limit INT
)
BEGIN
    SELECT 
        T.title,
        COUNT(TP.post_id) AS post_count
    FROM tags AS T
    LEFT JOIN tag_post AS TP ON T.id = TP.tag_id
    GROUP BY T.id
    ORDER BY post_count DESC
    LIMIT p_limit;
END //

DELIMITER ;