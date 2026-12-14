-- función para conocer la privacidad 
DROP FUNCTION IF EXISTS GetPrivacyOf;
DELIMITER //
CREATE FUNCTION GetPrivacyOf(p_user_id INT)
RETURNS BOOLEAN
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE privacy BOOLEAN;
    SELECT public INTO privacy
    FROM profile 
    WHERE user_id = p_user_id; 
    RETURN privacy;
END //
DELIMITER ;


DROP PROCEDURE IF EXISTS GetProfile;
DELIMITER //

CREATE PROCEDURE GetProfile(
    IN p_user_id INT
)
BEGIN
    DECLARE privacy BOOLEAN;
    SET privacy = GetPrivacyOf(p_user_id);

    IF privacy = TRUE THEN
        SELECT 
            P.username, 
            P.profilepicture, 
            P.biography,
            U.email
        FROM profile AS P
        INNER JOIN users AS U ON P.user_id = U.id
        WHERE P.user_id = p_user_id; 
    ELSE
        SELECT 
            P.username, 
            P.profilepicture,
            U.email
        FROM profile AS P
        INNER JOIN users AS U ON P.user_id = U.id
        WHERE P.user_id = p_user_id;
    END IF;
END //

DELIMITER ;



-- función que cuenta perfiles por username
DROP FUNCTION IF EXISTS CountProfiles;
DELIMITER //
CREATE FUNCTION CountProfiles(p_username VARCHAR(50))
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total INT;
    SELECT COUNT(*) INTO total
    FROM profile
    WHERE username LIKE CONCAT('%', p_username, '%');
    RETURN total;
END //
DELIMITER ;

-- obtener lista de perfiles
DROP PROCEDURE IF EXISTS GetProfiles;
DELIMITER //
CREATE PROCEDURE GetProfiles(
    IN p_username VARCHAR(50),
    IN ofs INT
)
BEGIN
    DECLARE profileCount INT;
    DECLARE offset_val INT;

    SET profileCount = CountProfiles(p_username);
    
    SET offset_val = ofs * 20;

    SELECT profileCount AS total_profiles;
    
    SELECT 
        P.user_id AS id,
        P.username AS username, 
        P.profilepicture AS picture
    FROM profile AS P
    WHERE P.username LIKE CONCAT('%', p_username, '%')
    LIMIT 20 OFFSET offset_val;
END //
DELIMITER ;


DROP PROCEDURE IF EXISTS UpdateUsername;
DELIMITER //
CREATE PROCEDURE UpdateUsername(IN p_user_id INT, IN p_username VARCHAR(50))
BEGIN
    UPDATE profile SET username = p_username WHERE user_id = p_user_id;
    SELECT ROW_COUNT() AS updated;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS UpdateProfilePicture;
DELIMITER //
CREATE PROCEDURE UpdateProfilePicture(IN p_user_id INT, IN p_picture VARCHAR(100))
BEGIN
    UPDATE profile SET profilepicture = p_picture WHERE user_id = p_user_id;
    SELECT ROW_COUNT() AS updated;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS UpdateBiography;
DELIMITER //
CREATE PROCEDURE UpdateBiography(IN p_user_id INT, IN p_biography VARCHAR(500))
BEGIN
    UPDATE profile SET biography = p_biography WHERE user_id = p_user_id;
    SELECT ROW_COUNT() AS updated;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS UpdateNotifications;
DELIMITER //
CREATE PROCEDURE UpdateNotifications(IN p_user_id INT)
BEGIN
    UPDATE profile SET notifications = NOT notifications WHERE user_id = p_user_id;
    SELECT ROW_COUNT() AS updated;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS UpdatePublic;
DELIMITER //
CREATE PROCEDURE UpdatePublic(IN p_user_id INT)
BEGIN
    UPDATE profile SET public = NOT public WHERE user_id = p_user_id;
    SELECT ROW_COUNT() AS updated;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS UpdateModeview;
DELIMITER //
CREATE PROCEDURE UpdateModeview(IN p_user_id INT)
BEGIN
    UPDATE profile SET modeview = NOT modeview WHERE user_id = p_user_id;
    SELECT ROW_COUNT() AS updated;
END //
DELIMITER ; 

-- obtener el nombre de usuario
DROP FUNCTION IF EXISTS GetUsernameOf;
DELIMITER //
CREATE FUNCTION GetUsernameOf(p_user_id INT)
RETURNS VARCHAR(50)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE usernameResult VARCHAR(50);
    SELECT username INTO usernameResult
    FROM profile
    WHERE user_id = p_user_id;
    RETURN usernameResult;
END //
DELIMITER ;

-- obtener la foto de perfil
DROP FUNCTION IF EXISTS GetProfilePicOf;
DELIMITER //
CREATE FUNCTION GetProfilePicOf(p_user_id INT)
RETURNS VARCHAR(50)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE profilepictureResult VARCHAR(100);
    SELECT profilepicture INTO profilepictureResult
    FROM profile
    WHERE user_id = p_user_id;
    RETURN profilepictureResult;
END //
DELIMITER ;


DROP PROCEDURE IF EXISTS GetProfileByUsername;
DELIMITER //

CREATE PROCEDURE GetProfileByUsername(
    IN p_username VARCHAR(50)
)
BEGIN
    SELECT 
        P.user_id AS id,
        P.username, 
        P.profilepicture, 
        P.biography,
        U.email
    FROM profile AS P
    INNER JOIN users AS U ON P.user_id = U.id
    WHERE P.username = p_username;
END //

DELIMITER ;