
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
SET character_set_connection=utf8mb4;


DROP PROCEDURE IF EXISTS `GetUsers`;
DELIMITER //

CREATE PROCEDURE GetUsers()
BEGIN
    SELECT 
        user_id, 
        name_user, 
        email, 
        user_type, 
        name_complete, 
        bio, 
        date_register, 
        acc_state
    FROM users;
END //

DELIMITER ;


DROP PROCEDURE IF EXISTS `AuthenticateUser`;
DELIMITER //

CREATE PROCEDURE AuthenticateUser(
    IN p_login_identifier VARCHAR(100)
)
BEGIN
    SELECT
        user_id,
        name_user,
        pass_hash,
        user_type,
        acc_state
    FROM users
    WHERE email = p_login_identifier OR name_user = p_login_identifier;
END //

DELIMITER ;


DROP PROCEDURE IF EXISTS `GetProfileCounts`;
DELIMITER //

CREATE PROCEDURE GetProfileCounts(
    IN p_user_id INT
)
BEGIN
    SELECT
        (SELECT COUNT(*) FROM followers WHERE following_id = p_user_id) AS total_followers, -- cuantos lo siguen
        (SELECT COUNT(*) FROM followers WHERE follower_id = p_user_id) AS total_following -- cuantos sigue
    FROM DUAL;
END //

DELIMITER ;


DROP PROCEDURE IF EXISTS `HandleUserFollow`;
DELIMITER //

CREATE PROCEDURE HandleUserFollow(
    IN p_follower_id INT,
    IN p_following_id INT
)
BEGIN
    DELETE FROM followers
    WHERE follower_id = p_follower_id AND following_id = p_following_id;
    
    IF ROW_COUNT() = 0 THEN
        INSERT INTO followers (follower_id, following_id, date_follow)
        VALUES (p_follower_id, p_following_id, NOW());
        
        SELECT 'FOLLOWED' AS result;
    ELSE
        SELECT 'UNFOLLOWED' AS result;
    END IF;
END //

DELIMITER ;


-- reportes
DROP PROCEDURE IF EXISTS `ReportNewPost`;
DELIMITER //

CREATE PROCEDURE ReportNewPost(
    IN p_post_id VARCHAR(24),
    IN p_reported_by INT,
    IN p_reason VARCHAR(255)
)
BEGIN
    INSERT INTO reports (
        post_id, 
        reported_by, 
        reason, 
        date_report, 
        report_state
    )
    VALUES (
        p_post_id, 
        p_reported_by, 
        p_reason, 
        NOW(), 
        'pending'
    );
    SELECT LAST_INSERT_ID() AS report_id;
END //

DELIMITER ;


DROP PROCEDURE IF EXISTS `UpdateReportState`;
DELIMITER //

CREATE PROCEDURE UpdateReportState(
    IN p_report_id INT,
    IN p_admin_id INT,
    IN p_new_state ENUM('pending', 'resolved', 'ignored'),
    IN p_actions_taken VARCHAR(500)
)
BEGIN
    UPDATE reports
    SET 
        report_state = p_new_state,
        actions_taken = p_actions_taken,
        admin_id = p_admin_id
    WHERE report_id = p_report_id;
    SELECT 'SUCCESS' AS status;
END //

DELIMITER ;


DROP PROCEDURE IF EXISTS `GetPendingReports`;
DELIMITER //

CREATE PROCEDURE GetPendingReports()
BEGIN
    SELECT
        r.report_id,
        r.post_id,
        r.reason AS motivo,
        r.date_report,
        u.name_user AS reported_by_user
    FROM reports r
    JOIN users u ON r.reported_by = u.user_id
    WHERE r.report_state = 'pending'
    ORDER BY r.date_report ASC;
END //

DELIMITER ;
