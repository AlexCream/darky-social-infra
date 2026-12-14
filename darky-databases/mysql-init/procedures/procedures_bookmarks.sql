-- procedimiento para añadir una bookmark 
DROP PROCEDURE IF EXISTS AddBookmark;
DELIMITER //
CREATE PROCEDURE AddBookmark(
    IN p_user_id INT,
    IN p_post_id VARCHAR(24) 
)
BEGIN
    INSERT INTO bookmarks (user_id, post_id, date_saved)
    VALUES (p_user_id, p_post_id, NOW())
    ON DUPLICATE KEY UPDATE date_saved = NOW();
    SELECT ROW_COUNT() AS added;
END //
DELIMITER ;

-- ----------------------------------------------------------------------------
-- procedimiento para eliminar una bookmark 
DROP PROCEDURE IF EXISTS RemoveBookmark;
DELIMITER //
CREATE PROCEDURE RemoveBookmark(
    IN p_user_id INT,
    IN p_post_id VARCHAR(24) 
)
BEGIN
    DELETE FROM bookmarks
    WHERE user_id = p_user_id AND post_id = p_post_id;
    SELECT ROW_COUNT() AS removed;
END //
DELIMITER ;

-- ----------------------------------------------------------------------------
-- procedimiento para obtener la lista de blogs guardados
DROP PROCEDURE IF EXISTS GetBookmarks;
DELIMITER //

CREATE PROCEDURE GetBookmarks(
    IN p_user_id INT,
    IN p_from_date DATETIME,
    IN p_offset INT
)
BEGIN
    SELECT 
        B.post_id,
        B.date_saved,
        P.date_created,
        Profile.username AS author_username,
        Profile.profilepicture AS author_picture
    FROM bookmarks AS B
    
    INNER JOIN posts AS P ON B.post_id = P.id
    INNER JOIN created_post AS CP ON P.id = CP.post_id
    INNER JOIN users AS U ON CP.user_id = U.id
    INNER JOIN profile AS Profile ON U.id = Profile.user_id

    WHERE B.user_id = p_user_id 
      AND (p_from_date IS NULL OR B.date_saved >= p_from_date)
      
    ORDER BY B.date_saved DESC
    LIMIT 20 OFFSET p_offset;
END //

DELIMITER ; 