SET SERVEROUTPUT ON SIZE 1000000;

-- ====================================================================
-- SCRIPT 1: MAIN TEST BLOCK FOR LIBRARY_PKG
-- ====================================================================
DECLARE
    v_count NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=============================================');
    DBMS_OUTPUT.PUT_LINE('STARTING LIBRARY_PKG TEST SUITE...');
    DBMS_OUTPUT.PUT_LINE('=============================================');

    -- TEST 1: A member in good standing loans an available book.
    -- EXPECTED: Success.
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- TEST 1: Successful Loan ---');
    BEGIN
        library_pkg.loan_book(p_member_id => 202, p_book_id => 103);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('! UNEXPECTED ERROR: ' || SQLERRM);
    END;

    -- TEST 2: A member tries to loan a book with no available copies.
    -- EXPECTED: "Book not available" error.
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- TEST 2: Attempt to Loan an Unavailable Book ---');
    BEGIN
        library_pkg.loan_book(p_member_id => 201, p_book_id => 102); -- Book 102 has 0 copies available
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('! UNEXPECTED ERROR: ' || SQLERRM);
    END;
    
    -- TEST 3: A suspended member tries to loan a book.
    -- EXPECTED: "Member suspended" error.
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- TEST 3: Suspended Member Attempts to Loan a Book ---');
    BEGIN
        library_pkg.loan_book(p_member_id => 203, p_book_id => 103); -- Member 203 is 'Suspended'
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('! UNEXPECTED ERROR: ' || SQLERRM);
    END;

    -- TEST 4: A valid book return.
    -- EXPECTED: Success.
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- TEST 4: Successful Book Return ---');
    BEGIN
        library_pkg.return_book(p_loan_id => 2); -- Corresponds to an active loan for book 102
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('! UNEXPECTED ERROR: ' || SQLERRM);
    END;

    -- TEST 5: An attempt to return a loan that doesn't exist or is already returned.
    -- EXPECTED: "Invalid loan" error.
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- TEST 5: Attempt to Return an Invalid Loan ---');
    BEGIN
        library_pkg.return_book(p_loan_id => 999); -- This loan_id does not exist
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('! UNEXPECTED ERROR: ' || SQLERRM);
    END;

    -- TEST 6: Using the Dynamic SQL function to get stats.
    -- EXPECTED: Correct counts.
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- TEST 6: Dynamic SQL Record Count ---');
    v_count := library_pkg.get_record_count(
        p_table_name   => 'MEMBERS',
        p_column_name  => 'MEMBERSHIP_STATUS',
        p_filter_value => 'Active'
    );
    DBMS_OUTPUT.PUT_LINE('Count of Active members: ' || v_count);

    DBMS_OUTPUT.PUT_LINE('=============================================');
    DBMS_OUTPUT.PUT_LINE('...TEST SUITE COMPLETE.');
    DBMS_OUTPUT.PUT_LINE('=============================================');

END;
/