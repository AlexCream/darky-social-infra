-- procedimiento para que un usuario siga a otro
DROP PROCEDURE IF EXISTS `UserFollow`;
DELIMITER //
CREATE PROCEDURE UserFollow(
    IN follower_id INT,
    IN following_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 0 AS Success;
    END;

    INSERT INTO followers (user_id_follows, user_id_followed)
    VALUES (follower_id, following_id);

    SELECT 1 AS Success;
END //
DELIMITER ;

-- procedimiento para que un usuario deje de seguir a otro
DROP PROCEDURE IF EXISTS `UserUnFollow`;
DELIMITER //
CREATE PROCEDURE UserUnFollow(
    IN follower_id INT,
    IN followed_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 0 AS Success;
    END;

    DELETE FROM followers
    WHERE user_id_follows = follower_id 
      AND user_id_followed = followed_id;
      
    IF ROW_COUNT() = 1 THEN        
        SELECT 1 AS Success;
    ELSE
        SELECT 0 AS Success;
    END IF;
END //
DELIMITER ;

-- Funcion para consultar si un usuario sigue a otro
DROP FUNCTION IF EXISTS DoUserFollowsUser;
DELIMITER //
CREATE FUNCTION DoUserFollowsUser(
    p_follower_id INT,
    p_following_id INT
)
RETURNS TINYINT(1)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE count_follow INT DEFAULT 0;
    
    SELECT COUNT(*)
      INTO count_follow
      FROM followers
     WHERE user_id_follows = p_follower_id
       AND user_id_followed = p_following_id;
       
    RETURN (count_follow > 0);
END //
DELIMITER ;

-- función para calcular la cantidad de seguidores
DROP FUNCTION IF EXISTS GetFollowersCount;
DELIMITER //
CREATE FUNCTION GetFollowersCount(
    p_user_id INT
)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total_followers INT DEFAULT 0;
    
    SELECT COUNT(*)
      INTO total_followers
      FROM followers
     WHERE user_id_followed = p_user_id;
     
    RETURN total_followers;
END //
DELIMITER ;

-- Funcion para contar la cantidad de seguidos
DROP FUNCTION IF EXISTS GetFollowingCount;
DELIMITER //
CREATE FUNCTION GetFollowingCount(
    p_user_id INT
)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total_following INT DEFAULT 0;
    
    SELECT COUNT(*)
      INTO total_following
      FROM followers
     WHERE user_id_follows = p_user_id;
     
    RETURN total_following;
END //
DELIMITER ;

-- procedimiento para obtener la lista de seguidores
DROP PROCEDURE IF EXISTS FollowersOf;
DELIMITER //
CREATE PROCEDURE FollowersOf(
    IN userID INT,
    IN ofs INT
)
BEGIN
    DECLARE offset_val INT;
    SET offset_val = ofs * 20;

    SELECT 
        U.id AS id, 
        P.username AS username,
        P.profilepicture AS picture
    FROM followers AS F
    INNER JOIN users AS U ON U.id = F.user_id_follows
    INNER JOIN profile AS P ON P.user_id = U.id
    WHERE F.user_id_followed = userID
    LIMIT 20 OFFSET offset_val;
END //
DELIMITER ;

-- procedimiento para obtener la lista de seguidos
DROP PROCEDURE IF EXISTS FollowedsOf;
DELIMITER //
CREATE PROCEDURE FollowedsOf(
    IN userID INT,
    IN ofs INT
)
BEGIN
    DECLARE offset_val INT;
    SET offset_val = ofs * 20;

    SELECT 
        U.id AS id, 
        P.username AS username,
        P.profilepicture AS picture
    FROM followers AS F
    INNER JOIN users AS U ON U.id = F.user_id_followed
    INNER JOIN profile AS P ON P.user_id = U.id
    WHERE F.user_id_follows = userID
    LIMIT 20 OFFSET offset_val;
END //
DELIMITER ;