USE companies_house_prod;

-- 1. Audit Log Table for Company Status Changes
CREATE TABLE IF NOT EXISTS company_status_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    company_number VARCHAR(50) NOT NULL,
    old_status VARCHAR(60),
    new_status VARCHAR(60),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

DROP TRIGGER IF EXISTS trg_company_status_update;
DROP PROCEDURE IF EXISTS sp_get_overdue_by_town;

DELIMITER //

-- 2. Trigger: Automatically log status transitions on UPDATE
CREATE TRIGGER trg_company_status_update
AFTER UPDATE ON company
FOR EACH ROW
BEGIN
    IF OLD.company_status <> NEW.company_status THEN
        INSERT INTO company_status_audit (company_number, old_status, new_status)
        VALUES (NEW.company_number, OLD.company_status, NEW.company_status);
    END IF;
END //

-- 3. Stored Procedure: Retrieve top N overdue active companies in a given town
CREATE PROCEDURE sp_get_overdue_by_town(IN p_town VARCHAR(80), IN p_limit INT)
BEGIN
    SELECT 
        company_number,
        company_name,
        company_category,
        conf_stmt_next_due_date,
        DATEDIFF(CURDATE(), conf_stmt_next_due_date) AS days_overdue
    FROM company
    WHERE company_status = 'Active'
      AND reg_address_post_town = p_town
      AND conf_stmt_next_due_date < CURDATE()
    ORDER BY days_overdue DESC
    LIMIT p_limit;
END //

DELIMITER ;

-- Test call (verify procedure works)
CALL sp_get_overdue_by_town('LONDON', 10);