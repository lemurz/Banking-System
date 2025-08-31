SELECT 
    c.customer_id,
    c.customer_code,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.phone,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance,
    b.branch_name
FROM customers c
LEFT JOIN accounts a ON c.customer_id = a.customer_id AND a.status = 'ACTIVE'
LEFT JOIN branches b ON c.branch_id = b.branch_id
WHERE c.status = 'ACTIVE'
GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name, 
         c.email, c.phone, b.branch_name
ORDER BY total_balance DESC;

SELECT 
    a.account_number,
    c.first_name || ' ' || c.last_name AS customer_name,
    at.type_name AS account_type,
    a.balance,
    a.available_balance,
    a.created_date,
    b.branch_name,
    CASE 
        WHEN a.balance < at.min_balance THEN 'Below Minimum'
        WHEN a.balance >= at.min_balance * 10 THEN 'High Balance'
        ELSE 'Normal'
    END AS balance_status
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
JOIN account_types at ON a.account_type_id = at.type_id
JOIN branches b ON a.branch_id = b.branch_id
WHERE a.status = 'ACTIVE'
ORDER BY a.balance DESC;

SELECT 
    t.transaction_date,
    t.transaction_number,
    a.account_number,
    c.first_name || ' ' || c.last_name AS customer_name,
    t.transaction_type,
    t.amount,
    t.balance_before,
    t.balance_after,
    t.description,
    e.first_name || ' ' || e.last_name AS processed_by,
    b.branch_name
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
LEFT JOIN employees e ON t.processed_by = e.employee_id
JOIN branches b ON t.branch_id = b.branch_id
WHERE t.transaction_date >= TRUNC(SYSDATE) - 30
ORDER BY t.transaction_date DESC, t.transaction_id DESC;

SELECT 
    DATE_TRUNC('month', t.transaction_date) AS month,
    t.transaction_type,
    COUNT(*) AS transaction_count,
    SUM(t.amount) AS total_amount,
    AVG(t.amount) AS average_amount,
    MIN(t.amount) AS min_amount,
    MAX(t.amount) AS max_amount
FROM transactions t
WHERE t.transaction_date >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -12)
    AND t.status = 'COMPLETED'
GROUP BY DATE_TRUNC('month', t.transaction_date), t.transaction_type
ORDER BY month DESC, t.transaction_type;

SELECT 
    l.loan_number,
    c.first_name || ' ' || c.last_name AS customer_name,
    lt.type_name AS loan_type,
    l.principal_amount,
    l.outstanding_balance,
    l.monthly_payment,
    l.interest_rate * 100 AS interest_rate_percent,
    l.term_months,
    l.application_date,
    l.approval_date,
    l.disbursement_date,
    l.next_payment_date,
    l.status,
    CASE 
        WHEN l.next_payment_date < SYSDATE AND l.status = 'ACTIVE' THEN 'Overdue'
        WHEN l.next_payment_date <= SYSDATE + 7 AND l.status = 'ACTIVE' THEN 'Due Soon'
        ELSE 'Current'
    END AS payment_status,
    b.branch_name
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN loan_types lt ON l.loan_type_id = lt.type_id
JOIN branches b ON l.branch_id = b.branch_id
ORDER BY l.application_date DESC;

SELECT 
    b.branch_name,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    SUM(a.balance) AS total_deposits,
    COUNT(DISTINCT l.loan_id) AS total_loans,
    SUM(l.outstanding_balance) AS total_loan_balance,
    COUNT(DISTINCT e.employee_id) AS total_employees
FROM branches b
LEFT JOIN customers c ON b.branch_id = c.branch_id AND c.status = 'ACTIVE'
LEFT JOIN accounts a ON b.branch_id = a.branch_id AND a.status = 'ACTIVE'
LEFT JOIN loans l ON b.branch_id = l.branch_id AND l.status IN ('ACTIVE', 'DISBURSED')
LEFT JOIN employees e ON b.branch_id = e.branch_id AND e.status = 'ACTIVE'
WHERE b.status = 'ACTIVE'
GROUP BY b.branch_id, b.branch_name
ORDER BY total_deposits DESC;

WITH monthly_transactions AS (
    SELECT 
        DATE_TRUNC('month', transaction_date) AS month,
        SUM(CASE WHEN transaction_type = 'DEPOSIT' THEN amount ELSE 0 END) AS deposits,
        SUM(CASE WHEN transaction_type = 'WITHDRAWAL' THEN amount ELSE 0 END) AS withdrawals,
        SUM(CASE WHEN transaction_type IN ('TRANSFER_IN', 'TRANSFER_OUT') THEN amount ELSE 0 END) AS transfers,
        COUNT(*) AS total_transactions
    FROM transactions
    WHERE transaction_date >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -12)
        AND status = 'COMPLETED'
    GROUP BY DATE_TRUNC('month', transaction_date)
)
SELECT 
    TO_CHAR(month, 'YYYY-MM') AS month,
    deposits,
    withdrawals,
    transfers,
    total_transactions,
    deposits - withdrawals AS net_flow
FROM monthly_transactions
ORDER BY month DESC;

SELECT 
    at.type_name AS account_type,
    COUNT(*) AS account_count,
    SUM(a.balance) AS total_balance,
    AVG(a.balance) AS average_balance,
    MIN(a.balance) AS min_balance,
    MAX(a.balance) AS max_balance,
    SUM(CASE WHEN a.balance < at.min_balance THEN 1 ELSE 0 END) AS below_minimum_count
FROM accounts a
JOIN account_types at ON a.account_type_id = at.type_id
WHERE a.status = 'ACTIVE'
GROUP BY at.type_id, at.type_name
ORDER BY total_balance DESC;

SELECT 
    c.customer_id,
    c.customer_code,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(t.transaction_id) AS transaction_count,
    SUM(CASE WHEN t.transaction_type = 'DEPOSIT' THEN t.amount ELSE 0 END) AS total_deposits,
    SUM(CASE WHEN t.transaction_type = 'WITHDRAWAL' THEN t.amount ELSE 0 END) AS total_withdrawals,
    SUM(CASE WHEN t.transaction_type IN ('TRANSFER_IN', 'TRANSFER_OUT') THEN t.amount ELSE 0 END) AS total_transfers,
    MAX(t.transaction_date) AS last_transaction_date
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_date >= TRUNC(SYSDATE) - 90
    AND t.status = 'COMPLETED'
    AND c.status = 'ACTIVE'
GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name
HAVING COUNT(t.transaction_id) >= 10
ORDER BY transaction_count DESC;

SELECT 
    l.loan_id,
    l.loan_number,
    c.first_name || ' ' || c.last_name AS customer_name,
    l.principal_amount,
    l.outstanding_balance,
    l.monthly_payment,
    COUNT(lp.payment_id) AS payments_made,
    SUM(lp.total_amount) AS total_paid,
    SUM(lp.principal_amount) AS principal_paid,
    SUM(lp.interest_amount) AS interest_paid,
    l.principal_amount - l.outstanding_balance AS principal_repaid,
    ROUND((l.principal_amount - l.outstanding_balance) / l.principal_amount * 100, 2) AS repayment_percentage
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN loan_payments lp ON l.loan_id = lp.loan_id AND lp.status = 'COMPLETED'
WHERE l.status IN ('ACTIVE', 'PAID_OFF')
GROUP BY l.loan_id, l.loan_number, c.first_name, c.last_name, 
         l.principal_amount, l.outstanding_balance, l.monthly_payment
ORDER BY l.disbursement_date DESC;
