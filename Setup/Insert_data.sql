INSERT INTO books VALUES (101, 'The Great Gatsby', 'F. Scott Fitzgerald', 3, 1);
INSERT INTO books VALUES (102, '1984', 'George Orwell', 2, 2); -- No copies available
INSERT INTO books VALUES (103, 'To Kill a Mockingbird', 'Harper Lee', 4, 0);

INSERT INTO members VALUES (201, 'Amit Sharma', 'Active');
INSERT INTO members VALUES (202, 'Priya Singh', 'Active');
INSERT INTO members VALUES (203, 'Rahul Kumar', 'Suspended'); -- Suspended member

INSERT INTO book_loans (book_id, member_id, loan_date, due_date, return_date) VALUES (101, 201, DATE '2025-09-15', DATE '2025-09-29', NULL); -- Active loan
INSERT INTO book_loans (book_id, member_id, loan_date, due_date, return_date) VALUES (102, 201, DATE '2025-09-10', DATE '2025-09-24', NULL); -- Active loan
INSERT INTO book_loans (book_id, member_id, loan_date, due_date, return_date) VALUES (102, 202, DATE '2025-09-20', DATE '2025-10-04', NULL); -- Active loan
INSERT INTO book_loans (book_id, member_id, loan_date, due_date, return_date) VALUES (103, 202, DATE '2025-08-01', DATE '2025-08-15', DATE '2025-08-14'); -- Returned loan

COMMIT;