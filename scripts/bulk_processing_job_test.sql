SET SERVEROUTPUT ON;

-- ====================================================================
-- SCRIPT 3: BULK PROCESSING BATCH JOB
-- ====================================================================
DECLARE
    -- Define a RECORD type to hold one row of data
    TYPE t_overdue_rec IS RECORD (
        loan_id   book_loans.loan_id%TYPE,
        member_id book_loans.member_id%TYPE
    );
    
    -- Define a collection of that record type
    TYPE t_overdue_table IS TABLE OF t_overdue_rec;
    v_overdue_loans t_overdue_table;
BEGIN
    -- Ensure the notices table is empty before we start
    EXECUTE IMMEDIATE 'TRUNCATE TABLE overdue_notices';
    
    -- Bulk Collect all overdue loans into the collection
    SELECT loan_id, member_id
    BULK COLLECT INTO v_overdue_loans
    FROM book_loans
    WHERE return_date IS NULL AND due_date < TRUNC(SYSDATE);
    
    IF v_overdue_loans.COUNT > 0 THEN
        -- FORALL inserts all notices in a single, efficient operation
        FORALL i IN 1..v_overdue_loans.COUNT
            INSERT INTO overdue_notices (loan_id, member_id, notice_date)
            VALUES (v_overdue_loans(i).loan_id, v_overdue_loans(i).member_id, SYSDATE);

        DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' overdue notices have been generated.');
        COMMIT;
    ELSE
        DBMS_OUTPUT.PUT_LINE('No overdue books found.');
    END IF;
END;
/

-- Verify the results by checking the table
SELECT * FROM overdue_notices;