-- Package body
CREATE OR REPLACE PACKAGE BODY library_pkg AS
    
    -- A private procedure only accessible inside the package. 
    PROCEDURE log_activity (
        p_log_message IN VARCHAR2
    ) AS
        -- Specifying it as an Autonomous transaction so that it is commited irrespective of failure of other tasks.
        PRAGMA autonomous_transaction;
    BEGIN
        INSERT INTO library_logs (
            log_message,
            log_timestamp
        ) VALUES ( p_log_message,
                   sysdate );

        COMMIT;
    END;

    FUNCTION get_overdue_fee (
        p_loan_id IN NUMBER
    ) RETURN NUMBER AS
        v_due_date    book_loans.due_date%TYPE;
        v_return_date book_loans.return_date%TYPE;
        v_late_days   NUMBER;
    BEGIN
        SELECT
            due_date,
            return_date
        INTO
            v_due_date,
            v_return_date
        FROM
            book_loans
        WHERE
            loan_id = p_loan_id;

        v_late_days := trunc(v_return_date) - trunc(v_due_date);
        IF v_late_days > 0 THEN
            RETURN v_late_days * 10;
        ELSE
            RETURN 0;
        END IF;
    END;

    FUNCTION get_record_count (
        p_table_name   IN VARCHAR2,
        p_column_name  IN VARCHAR2,
        p_filter_value IN VARCHAR2
    ) RETURN NUMBER AS

        v_table_name  VARCHAR2(1000);
        v_column_name VARCHAR2(1000);
        v_result      NUMBER;
        v_sql         VARCHAR2(1000);
    BEGIN
        v_table_name := dbms_assert.simple_sql_name(p_table_name);
        v_column_name := dbms_assert.simple_sql_name(p_column_name);
        v_sql := 'SELECT COUNT(*) FROM '
                 || v_table_name
                 || ' WHERE '
                 || v_column_name
                 || ' = :1';
        EXECUTE IMMEDIATE v_sql
        INTO v_result
            USING p_filter_value;
        RETURN v_result;
    EXCEPTION
        WHEN OTHERS THEN
            dbms_output.put_line('OOPS! Unexpected error.'
                                 || chr(10)
                                 || 'Error code: '
                                 || sqlcode
                                 || chr(10)
                                 || 'Error message: '
                                 || sqlerrm);

            RETURN 0;
    END;
    

    -- Public procedure to loan a book by a member
    PROCEDURE loan_book (
        p_member_id IN NUMBER,
        p_book_id   IN NUMBER
    ) AS
        -- Declaration of variables
        v_log_message       VARCHAR2(1000) := NULL;
        v_membership_status members.membership_status%TYPE;
        v_member_name       members.member_name%TYPE;
        v_title             books.title%TYPE;
        v_on_loan_count     books.on_loan_count%TYPE;
        v_total_inventory   books.total_inventory%TYPE;
    BEGIN
        -- Logging the attempt
        v_log_message := 'Loan attempt for member: '
                         || p_member_id
                         || 'and book_id: '
                         || p_book_id;
        log_activity(v_log_message);
        SELECT
            member_name,
            membership_status
        INTO
            v_member_name,
            v_membership_status
        FROM
            members
        WHERE
            member_id = p_member_id;

        IF upper(trim(v_membership_status)) != 'ACTIVE' THEN
            RAISE ex_member_suspended;
        END IF;
        SELECT
            title,
            on_loan_count,
            total_inventory
        INTO
            v_title,
            v_on_loan_count,
            v_total_inventory
        FROM
            books
        WHERE
            book_id = p_book_id;

        IF v_on_loan_count >= v_total_inventory THEN
            RAISE ex_book_unavailable;
        END IF;
        UPDATE books
        SET
            on_loan_count = on_loan_count + 1
        WHERE
            book_id = p_book_id;

        INSERT INTO book_loans (
            book_id,
            member_id,
            loan_date,
            due_date,
            return_date
        ) VALUES ( p_book_id,
                   p_member_id,
                   sysdate,
                   sysdate + 14,
                   NULL );

        v_log_message := 'Loan successful for member: '
                         || p_member_id
                         || 'and book_id: '
                         || p_book_id;
        log_activity(v_log_message);
        COMMIT;
    EXCEPTION
        WHEN ex_member_suspended THEN
            dbms_output.put_line('Member suspended, kindly reactivate membership for member_id: '
                                 || p_member_id
                                 || ' and member name: '
                                 || v_member_name);
            ROLLBACK;
        WHEN ex_book_unavailable THEN
            dbms_output.put_line('Book not available in the inventory, book_id: '
                                 || p_book_id
                                 || ' and book title: '
                                 || v_title);
            ROLLBACK;
        WHEN OTHERS THEN
            dbms_output.put_line('OOPS! Unexpected error.'
                                 || chr(10)
                                 || 'Error code: '
                                 || sqlcode
                                 || chr(10)
                                 || 'Error message: '
                                 || sqlerrm);

            ROLLBACK;
    END;

    PROCEDURE return_book (
        p_loan_id IN NUMBER
    ) AS
        v_book_id  book_loans.book_id%TYPE;
        v_late_fee NUMBER;
    BEGIN
        log_activity('Return attempt for loan: ' || p_loan_id);
        UPDATE book_loans
        SET
            return_date = sysdate
        WHERE
                loan_id = p_loan_id
            AND return_date IS NULL;

        IF SQL%rowcount = 0 THEN
            RAISE ex_invalid_loan;
        END IF;
        SELECT
            book_id
        INTO v_book_id
        FROM
            book_loans
        WHERE
            loan_id = p_loan_id;

        UPDATE books
        SET
            on_loan_count = on_loan_count - 1
        WHERE
            book_id = v_book_id;

        v_late_fee := get_overdue_fee(p_loan_id);
        IF v_late_fee > 0 THEN
            dbms_output.put_line('Please collect overdue fee of: ' || v_late_fee);
        END IF;
        log_activity('Return successfull for loan: ' || p_loan_id);
        COMMIT;
    EXCEPTION
        WHEN ex_invalid_loan THEN
            dbms_output.put_line('Invalid return. Kindly check the validity of loan id or if the book is already returned.');
            ROLLBACK;
        WHEN OTHERS THEN
            dbms_output.put_line('OOPS! Unexpected error.'
                                 || chr(10)
                                 || 'Error code: '
                                 || sqlcode
                                 || chr(10)
                                 || 'Error message: '
                                 || sqlerrm);

            ROLLBACK;
    END;

END;
/