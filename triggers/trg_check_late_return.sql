CREATE OR REPLACE TRIGGER trg_check_late_return 
AFTER UPDATE OF return_date ON book_loans 
FOR EACH ROW
DECLARE
    overdue_days NUMBER := 0;
BEGIN
    IF :NEW.return_date is NOT NULL THEN
       overdue_days := :NEW.return_date - :NEW.due_date;
    END IF;
    
    IF overdue_days >30 THEN
        UPDATE members set membership_status = 'Suspended' where member_id = :NEW.member_id;
    END IF;
    
END;