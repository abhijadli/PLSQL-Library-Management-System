-- Package specifcation
CREATE OR REPLACE PACKAGE library_pkg AS
    ex_book_unavailable EXCEPTION;
    ex_member_suspended EXCEPTION;
    ex_invalid_loan EXCEPTION;
    PROCEDURE loan_book (
        p_member_id IN NUMBER,
        p_book_id   IN NUMBER
    );

    PROCEDURE return_book (
        p_loan_id IN NUMBER
    );

    FUNCTION get_overdue_fee (
        p_loan_id IN NUMBER
    ) RETURN NUMBER;

    FUNCTION get_record_count (
        p_table_name   IN VARCHAR2,
        p_column_name  IN VARCHAR2,
        p_filter_value IN VARCHAR2
    ) RETURN NUMBER;

END;
/
