-- obtener lista de todos los tipos de reporte
DROP PROCEDURE IF EXISTS Admin_GetReportTypes;
DELIMITER //

CREATE PROCEDURE Admin_GetReportTypes()
BEGIN
    SELECT 
        id, 
        title, 
        rep_priority
    FROM report_type
    ORDER BY rep_priority DESC, title ASC;
END //

DELIMITER ;

------------------------------------------------------------------------------
-- añadir un nuevo tipo de reporte
DROP PROCEDURE IF EXISTS Admin_CreateReportType;
DELIMITER //

CREATE PROCEDURE Admin_CreateReportType(
    IN p_title VARCHAR(50),
    IN p_priority INT
)
BEGIN
    INSERT INTO report_type (title, rep_priority)
    VALUES (p_title, p_priority);
    
    SELECT LAST_INSERT_ID() AS new_id;
END //

DELIMITER ;

------------------------------------------------------------------------------
-- editar tipo de reporte existente
DROP PROCEDURE IF EXISTS Admin_UpdateReportType;
DELIMITER //

CREATE PROCEDURE Admin_UpdateReportType(
    IN p_id INT,
    IN p_title VARCHAR(50),
    IN p_priority INT
)
BEGIN
    UPDATE report_type
    SET 
        title = p_title,
        rep_priority = p_priority
    WHERE id = p_id;
    
    SELECT ROW_COUNT() AS updated;
END //

DELIMITER ;

------------------------------------------------------------------------------
-- eliminar tipo de reporte
DROP PROCEDURE IF EXISTS Admin_DeleteReportType;
DELIMITER //

CREATE PROCEDURE Admin_DeleteReportType(
    IN p_id INT
)
BEGIN
    DECLARE usage_count INT DEFAULT 0;

    SELECT COUNT(*) INTO usage_count
    FROM reports
    WHERE type_id = p_id;
    
    IF usage_count = 0 THEN
        DELETE FROM report_type WHERE id = p_id;
        SELECT ROW_COUNT() AS deleted;
    ELSE
        SELECT 0 AS deleted;
    END IF;
END //

DELIMITER ;