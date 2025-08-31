-- Fix loan insertions - use correct column names
-- Insert sample loans with proper column names

INSERT INTO loans (loan_id, loan_number, customer_id, loan_type_id, principal_amount, interest_rate, term_months, monthly_payment, outstanding_balance, next_payment_date, branch_id, approved_by, disbursed_by, status) VALUES
(loan_seq.NEXTVAL, 'LOAN' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '001', 1001, 1, 200000.00, 0.1200, 36, 6652.00, 200000.00, ADD_MONTHS(SYSDATE, 1), 3001, 2001, 2001, 'ACTIVE');

INSERT INTO loans (loan_id, loan_number, customer_id, loan_type_id, principal_amount, interest_rate, term_months, monthly_payment, outstanding_balance, next_payment_date, branch_id, approved_by, disbursed_by, status) VALUES
(loan_seq.NEXTVAL, 'LOAN' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '002', 1003, 2, 2500000.00, 0.0850, 240, 23847.00, 2500000.00, ADD_MONTHS(SYSDATE, 1), 3003, 2003, 2003, 'ACTIVE');

COMMIT;

-- Verify all data is inserted correctly
SELECT 'Account Types' as table_name, COUNT(*) as record_count FROM account_types
UNION ALL
SELECT 'Loan Types', COUNT(*) FROM loan_types
UNION ALL
SELECT 'Branches', COUNT(*) FROM branches
UNION ALL
SELECT 'Employees', COUNT(*) FROM employees
UNION ALL
SELECT 'Customers', COUNT(*) FROM customers
UNION ALL
SELECT 'Accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'Transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'Loans', COUNT(*) FROM loans
ORDER BY table_name;

-- Show sample data from key tables
SELECT 'Sample Customers:' as info FROM dual;
SELECT customer_code, first_name || ' ' || last_name as name, email FROM customers WHERE ROWNUM <= 3;

SELECT 'Sample Accounts:' as info FROM dual;
SELECT account_number, balance, at.type_name FROM accounts a 
JOIN account_types at ON a.account_type_id = at.type_id 
WHERE ROWNUM <= 5;

SELECT 'Sample Transactions:' as info FROM dual;
SELECT transaction_number, transaction_type, amount FROM transactions WHERE ROWNUM <= 3;
