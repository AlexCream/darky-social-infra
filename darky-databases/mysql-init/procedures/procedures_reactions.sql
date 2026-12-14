-- añadir o actualizar un puntaje
DROP PROCEDURE IF EXISTS AddOrUpdateReaction;
DELIMITER //

CREATE PROCEDURE AddOrUpdateReaction(
    IN p_user_id INT,
    IN p_post_id VARCHAR(24),
    IN p_stars INT
)
BEGIN
    IF p_stars = 0 THEN
        DELETE FROM reactions 
        WHERE user_id = p_user_id AND post_id = p_post_id;
    ELSE
        INSERT INTO reactions (user_id, post_id, stars)
        VALUES (p_user_id, p_post_id, p_stars)
        ON DUPLICATE KEY UPDATE stars = p_stars;
    END IF;

    SELECT ROW_COUNT() AS affected;
END //

DELIMITER ;

-- obtener puntaje promedio de un post
DROP FUNCTION IF EXISTS GetPostAverageStars;
DELIMITER //

CREATE FUNCTION GetPostAverageStars(
    IN p_post_id VARCHAR(24)
)
RETURNS DECIMAL(3,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE avgStars DECIMAL(3,2);

    SELECT AVG(stars) INTO avgStars
    FROM reactions
    WHERE post_id = p_post_id;

    RETURN IFNULL(avgStars, 0);
END //

DELIMITER ;