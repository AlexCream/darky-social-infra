-- crear notificación
DROP PROCEDURE IF EXISTS CreateNotification;
DELIMITER //

CREATE PROCEDURE CreateNotification(
    IN p_user_id INT,
    IN p_type VARCHAR(50),
    IN p_source_id INT,
    IN p_reference_id VARCHAR(24)
)
BEGIN
    INSERT INTO notifications (
        user_id, 
        type, 
        source_id, 
        reference_id, 
        created_at,
        is_read
    )
    VALUES (
        p_user_id, 
        p_type, 
        p_source_id, 
        p_reference_id, 
        NOW(),
        FALSE
    );
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- obtener lista de notificaciones
DROP PROCEDURE IF EXISTS GetNotificationsForUser;
DELIMITER //

CREATE PROCEDURE GetNotificationsForUser(
    IN p_user_id INT,
    IN p_offset INT
)
BEGIN
    SELECT
        N.id,
        N.type,
        N.reference_id,
        N.is_read,
        N.created_at,
        P.username AS source_username,
        P.profilepicture AS source_picture
    FROM notifications AS N
    INNER JOIN profile AS P ON N.source_id = P.user_id
    WHERE N.user_id = p_user_id
    ORDER BY N.created_at DESC
    LIMIT 15 OFFSET p_offset;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- marcar como leida una notificación
DROP PROCEDURE IF EXISTS MarkNotificationAsRead;
DELIMITER //

CREATE PROCEDURE MarkNotificationAsRead(
    IN p_notification_id INT,
    IN p_user_id INT
)
BEGIN
    UPDATE notifications
    SET is_read = TRUE
    WHERE id = p_notification_id AND user_id = p_user_id;
    
    SELECT ROW_COUNT() AS updated;
END //

DELIMITER ;