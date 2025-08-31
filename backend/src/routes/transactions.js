const express = require('express');
const { executeQuery } = require('../config/database');
const router = express.Router();

router.get('/', async (req, res) => {
    try {
        const { limit = 50, offset = 0, accountNumber, transactionType, startDate, endDate } = req.query;
        
        let query = `
            SELECT 
                t.transaction_id,
                t.transaction_number,
                t.transaction_type,
                t.amount,
                t.balance_before,
                t.balance_after,
                t.description,
                t.transaction_date,
                t.status,
                a.account_number,
                c.first_name || ' ' || c.last_name as customer_name,
                e.first_name || ' ' || e.last_name as processed_by,
                b.branch_name
            FROM transactions t
            JOIN accounts a ON t.account_id = a.account_id
            JOIN customers c ON a.customer_id = c.customer_id
            LEFT JOIN employees e ON t.processed_by = e.employee_id
            JOIN branches b ON t.branch_id = b.branch_id
            WHERE 1=1
        `;
        
        const binds = [];
        
        if (accountNumber) {
            query += ` AND a.account_number = :accountNumber`;
            binds.push(accountNumber);
        }
        
        if (transactionType) {
            query += ` AND t.transaction_type = :transactionType`;
            binds.push(transactionType);
        }
        
        if (startDate) {
            query += ` AND t.transaction_date >= :startDate`;
            binds.push(new Date(startDate));
        }
        
        if (endDate) {
            query += ` AND t.transaction_date <= :endDate`;
            binds.push(new Date(endDate));
        }
        
        query += ` ORDER BY t.transaction_date DESC, t.transaction_id DESC
                   OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY`;
        
        binds.push(parseInt(offset), parseInt(limit));

        const result = await executeQuery(query, binds);

        res.json({
            success: true,
            data: result.rows,
            pagination: {
                limit: parseInt(limit),
                offset: parseInt(offset),
                count: result.rows.length
            }
        });
    } catch (error) {
        console.error('Get transactions error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve transactions'
        });
    }
});

router.get('/:transactionId', async (req, res) => {
    try {
        const { transactionId } = req.params;
        
        const query = `
            SELECT 
                t.*,
                a.account_number,
                c.first_name || ' ' || c.last_name as customer_name,
                e.first_name || ' ' || e.last_name as processed_by,
                b.branch_name,
                ref_a.account_number as reference_account_number
            FROM transactions t
            JOIN accounts a ON t.account_id = a.account_id
            JOIN customers c ON a.customer_id = c.customer_id
            LEFT JOIN employees e ON t.processed_by = e.employee_id
            JOIN branches b ON t.branch_id = b.branch_id
            LEFT JOIN accounts ref_a ON t.reference_account_id = ref_a.account_id
            WHERE t.transaction_id = :transactionId
        `;

        const result = await executeQuery(query, [transactionId]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({
                error: 'Transaction not found'
            });
        }

        res.json({
            success: true,
            data: result.rows[0]
        });
    } catch (error) {
        console.error('Get transaction error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve transaction'
        });
    }
});

module.exports = router;
