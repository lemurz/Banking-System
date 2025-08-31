const express = require('express');
const { executeQuery } = require('../config/database');
const router = express.Router();

router.get('/dashboard', async (req, res) => {
    try {
        const dashboardQuery = `
            SELECT 
                (SELECT COUNT(*) FROM customers WHERE status = 'ACTIVE') as total_customers,
                (SELECT COUNT(*) FROM accounts WHERE status = 'ACTIVE') as total_accounts,
                (SELECT SUM(balance) FROM accounts WHERE status = 'ACTIVE') as total_deposits,
                (SELECT COUNT(*) FROM loans WHERE status IN ('ACTIVE', 'DISBURSED')) as active_loans,
                (SELECT SUM(outstanding_balance) FROM loans WHERE status IN ('ACTIVE', 'DISBURSED')) as total_loan_balance,
                (SELECT COUNT(*) FROM transactions WHERE transaction_date >= TRUNC(SYSDATE)) as today_transactions,
                (SELECT SUM(amount) FROM transactions WHERE transaction_date >= TRUNC(SYSDATE) AND transaction_type = 'DEPOSIT') as today_deposits,
                (SELECT SUM(amount) FROM transactions WHERE transaction_date >= TRUNC(SYSDATE) AND transaction_type = 'WITHDRAWAL') as today_withdrawals
            FROM dual
        `;

        const result = await executeQuery(dashboardQuery);

        res.json({
            success: true,
            data: result.rows[0]
        });
    } catch (error) {
        console.error('Dashboard report error:', error);
        res.status(500).json({
            error: error.message || 'Failed to generate dashboard report'
        });
    }
});

router.get('/customer-summary', async (req, res) => {
    try {
        const query = `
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
            ORDER BY total_balance DESC NULLS LAST
        `;

        const result = await executeQuery(query);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Customer summary report error:', error);
        res.status(500).json({
            error: error.message || 'Failed to generate customer summary report'
        });
    }
});

router.get('/branch-performance', async (req, res) => {
    try {
        const query = `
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
            ORDER BY total_deposits DESC NULLS LAST
        `;

        const result = await executeQuery(query);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Branch performance report error:', error);
        res.status(500).json({
            error: error.message || 'Failed to generate branch performance report'
        });
    }
});

router.get('/transaction-summary', async (req, res) => {
    try {
        const { startDate, endDate } = req.query;
        
        let query = `
            SELECT 
                TRUNC(t.transaction_date) AS transaction_date,
                t.transaction_type,
                COUNT(*) AS transaction_count,
                SUM(t.amount) AS total_amount,
                AVG(t.amount) AS average_amount
            FROM transactions t
            WHERE t.status = 'COMPLETED'
        `;
        
        const binds = [];
        
        if (startDate) {
            query += ` AND t.transaction_date >= :startDate`;
            binds.push(new Date(startDate));
        } else {
            query += ` AND t.transaction_date >= TRUNC(SYSDATE) - 30`;
        }
        
        if (endDate) {
            query += ` AND t.transaction_date <= :endDate`;
            binds.push(new Date(endDate));
        }
        
        query += ` GROUP BY TRUNC(t.transaction_date), t.transaction_type
                   ORDER BY transaction_date DESC, t.transaction_type`;

        const result = await executeQuery(query, binds);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Transaction summary report error:', error);
        res.status(500).json({
            error: error.message || 'Failed to generate transaction summary report'
        });
    }
});

router.get('/loan-portfolio', async (req, res) => {
    try {
        const query = `
            SELECT 
                lt.type_name AS loan_type,
                COUNT(*) AS loan_count,
                SUM(l.principal_amount) AS total_principal,
                SUM(l.outstanding_balance) AS total_outstanding,
                AVG(l.interest_rate) AS average_interest_rate,
                SUM(CASE WHEN l.status = 'PENDING' THEN 1 ELSE 0 END) AS pending_count,
                SUM(CASE WHEN l.status = 'ACTIVE' THEN 1 ELSE 0 END) AS active_count,
                SUM(CASE WHEN l.status = 'PAID_OFF' THEN 1 ELSE 0 END) AS paid_off_count,
                SUM(CASE WHEN l.next_payment_date < SYSDATE AND l.status = 'ACTIVE' THEN 1 ELSE 0 END) AS overdue_count
            FROM loans l
            JOIN loan_types lt ON l.loan_type_id = lt.type_id
            GROUP BY lt.type_id, lt.type_name
            ORDER BY total_outstanding DESC
        `;

        const result = await executeQuery(query);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Loan portfolio report error:', error);
        res.status(500).json({
            error: error.message || 'Failed to generate loan portfolio report'
        });
    }
});

router.get('/account-types', async (req, res) => {
    try {
        const query = `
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
            ORDER BY total_balance DESC
        `;

        const result = await executeQuery(query);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Account types report error:', error);
        res.status(500).json({
            error: error.message || 'Failed to generate account types report'
        });
    }
});

router.get('/monthly-trends', async (req, res) => {
    try {
        const query = `
            WITH monthly_data AS (
                SELECT 
                    TO_CHAR(t.transaction_date, 'YYYY-MM') AS month,
                    SUM(CASE WHEN t.transaction_type = 'DEPOSIT' THEN t.amount ELSE 0 END) AS deposits,
                    SUM(CASE WHEN t.transaction_type = 'WITHDRAWAL' THEN t.amount ELSE 0 END) AS withdrawals,
                    SUM(CASE WHEN t.transaction_type IN ('TRANSFER_IN', 'TRANSFER_OUT') THEN t.amount ELSE 0 END) AS transfers,
                    COUNT(*) AS total_transactions
                FROM transactions t
                WHERE t.transaction_date >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -12)
                    AND t.status = 'COMPLETED'
                GROUP BY TO_CHAR(t.transaction_date, 'YYYY-MM')
            )
            SELECT 
                month,
                deposits,
                withdrawals,
                transfers,
                total_transactions,
                deposits - withdrawals AS net_flow
            FROM monthly_data
            ORDER BY month DESC
        `;

        const result = await executeQuery(query);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Monthly trends report error:', error);
        res.status(500).json({
            error: error.message || 'Failed to generate monthly trends report'
        });
    }
});

module.exports = router;
