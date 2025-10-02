-- PART A: Manually make a loan very overdue (more than 30 days)
BEGIN
    UPDATE book_loans
       SET due_date = SYSDATE - 45
     WHERE loan_id = 1; -- This loan is for member 201
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Setup complete: Loan 1 is now very overdue.');
END;
/

-- PART B: Return the overdue book, which will fire the trigger
SET SERVEROUTPUT ON;
BEGIN
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- TRIGGER TEST: Returning a very late book ---');
    -- When this runs, the trigger should fire and suspend member 201
    library_pkg.return_book(p_loan_id => 1);
END;
/

-- Verify the trigger worked by checking the member's status
SELECT member_id, member_name, membership_status FROM members WHERE member_id = 201;
-- EXPECTED: membership_status should now be 'Suspended'