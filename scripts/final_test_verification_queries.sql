-- Check the final state of the book inventory
SELECT * FROM books ORDER BY book_id;

-- Check the final state of members (member 201 should be 'Suspended')
SELECT * FROM members ORDER BY member_id;

-- Check the final state of loans (loans 1 and 2 should have a return_date)
SELECT * FROM book_loans ORDER BY loan_id;

-- Check the audit log to see a history of all attempted actions
SELECT * FROM library_logs ORDER BY log_id;

-- Check the results of the bulk processing job
SELECT * FROM overdue_notices;