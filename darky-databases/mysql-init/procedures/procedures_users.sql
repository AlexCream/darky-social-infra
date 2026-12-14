-- insertar un nuevo usuario
DROP PROCEDURE IF EXISTS `InsertUser`;
DELIMITER //

CREATE PROCEDURE InsertUser(
    IN newEmail VARCHAR(100),
    IN newPass_hash VARCHAR(255),
    IN newUsername VARCHAR(50)
)
BEGIN
    DECLARE newUserId INT;
    DECLARE userRoleID INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT id INTO userRoleID FROM roles WHERE rolename = 'user' LIMIT 1;

    START TRANSACTION;

    INSERT INTO users (email, pass_hash, date_register, user_status, verified)
    VALUES (newEmail, newPass_hash, NOW(), TRUE, FALSE);
    
    SET newUserId = LAST_INSERT_ID();

    INSERT INTO profile (user_id, username)
    VALUES (newUserId, newUsername);
    
    INSERT INTO user_roles (user_id, role_id)
    VALUES (newUserId, userRoleID);

    COMMIT;
    SELECT newUserId AS id; 
END //

DELIMITER ;


-- obtener todos los usuarios
DROP PROCEDURE IF EXISTS `GetUsers`;
DELIMITER //

CREATE PROCEDURE GetUsers()
BEGIN
    SELECT 
        id, 
        email, 
        date_register, 
        user_status,
        verified
    FROM users;
END //

DELIMITER ; 


-- autenticacion
DROP PROCEDURE IF EXISTS `AuthenticateUser`;
DELIMITER //

CREATE PROCEDURE AuthenticateUser( 
    IN p_email VARCHAR(100) 
)
BEGIN
    SELECT 
        U.id AS user_id, 
        U.pass_hash, 
        R.rolename
    FROM users AS U
    INNER JOIN user_roles AS UR ON U.id = UR.user_id
    INNER JOIN roles AS R ON UR.role_id = R.id
    WHERE U.email = p_email AND U.user_status = TRUE;
END //

DELIMITER ;

-- verificar username 
DROP PROCEDURE IF EXISTS IsUsernameUsed;
DROP FUNCTION IF EXISTS IsUsernameUsed;

DELIMITER //
CREATE PROCEDURE IsUsernameUsed(
    IN p_username VARCHAR(50)
)
BEGIN
    DECLARE count_val INT DEFAULT 0;
    
    SELECT COUNT(*) INTO count_val 
    FROM profile 
    WHERE username = p_username;
    
    SELECT (count_val > 0) AS is_used;
END //
DELIMITER ;


-- verificar email
DROP PROCEDURE IF EXISTS IsEmailUsed;
DROP FUNCTION IF EXISTS IsEmailUsed;

DELIMITER //
CREATE PROCEDURE IsEmailUsed(
    IN p_email VARCHAR(100)
)
BEGIN
    DECLARE count_val INT DEFAULT 0;
    
    SELECT COUNT(*) INTO count_val 
    FROM users 
    WHERE email = p_email;
    
    SELECT (count_val > 0) AS is_used;
END //
DELIMITER ;


-- Selecciona solo el hash de la contraseña para ese correo
DROP PROCEDURE IF EXISTS GetUserPassword;
DELIMITER //

CREATE PROCEDURE GetUserPassword(
    IN p_email VARCHAR(100)
)
BEGIN
    SELECT id, pass_hash
    FROM users
    WHERE email = p_email
    LIMIT 1;
END //

DELIMITER ;


-- cambiar contraseña
DROP PROCEDURE IF EXISTS UpdatePassword;
DELIMITER //

CREATE PROCEDURE UpdatePassword(
    IN p_user_id INT,
    IN p_new_pass_hash VARCHAR(255) -- recibe hash, no la contraseña plana
)
BEGIN
    UPDATE users
    SET pass_hash = p_new_pass_hash
    WHERE id = p_user_id;
    SELECT ROW_COUNT() AS updated;
END //

DELIMITER ;
