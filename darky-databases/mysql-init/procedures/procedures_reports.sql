-- insertar un nuevo reporte
DROP PROCEDURE IF EXISTS `ReportNewPost`;
DELIMITER //
CREATE PROCEDURE ReportNewPost(
    IN p_post_id VARCHAR(24),
    IN p_user_id INT, -- quien reporta
    IN p_reason VARCHAR(255)
)
BEGIN
    DECLARE p_type_id INT;
    SELECT id INTO p_type_id FROM report_type WHERE title = p_reason LIMIT 1;
    
    INSERT INTO reports (
        user_reported_id, 
        post_id, 
        type_id, 
        date_reported
    )
    VALUES (
        p_user_id, 
        p_post_id, 
        p_type_id, 
        NOW()
    );
    SELECT LAST_INSERT_ID() AS report_id;
END //
DELIMITER ;

-- actualizar el estado de un reporte 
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
    WHERE id = p_report_id;
    SELECT 'SUCCESS' AS status;
END //
DELIMITER ;

-- obtener reportes pendientes
DROP PROCEDURE IF EXISTS `GetPendingReports`;
DELIMITER //
CREATE PROCEDURE GetPendingReports()
BEGIN
    SELECT
        r.id AS report_id,
        r.post_id,
        rt.title AS motivo,
        r.date_reported,
        p.username AS reported_by_user
    FROM reports r
    INNER JOIN report_type rt ON r.type_id = rt.id
    INNER JOIN users u ON r.user_reported_id = u.id
    INNER JOIN profile p ON u.id = p.user_id
    WHERE r.report_state = 'pending' 
    ORDER BY r.date_reported ASC;
END //
DELIMITER ;