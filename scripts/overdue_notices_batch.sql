DECLARE
    TYPE c_loan_id IS TABLE OF book_loans.loan_id%TYPE;
    TYPE c_member_id IS TABLE OF book_loans.member_id%type;
    
    v_loan_id c_loan_id := c_loan_id();
    v_member_id c_member_id := c_member_id();
BEGIN
    SELECT loan_id, member_id BULK COLLECT INTO v_loan_id, v_member_id from book_loans where return_date is NULL and trunc(due_date) < trunc(sysdate);
    
    Forall i in 1..v_loan_id.count
        INSERT INTO overdue_notices values (v_loan_id(i), v_member_id(i), SYSDATE);
        
    dbms_output.put_line('The number of total notices generated: ' || SQL%ROWCOUNT);
    commit;

END;
/