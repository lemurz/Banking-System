const express = require('express');
const { executeQuery, executeProcedure, oracledb } = require('../config/database');
const router = express.Router();

// GET all accounts
router.get('/', async (req, res) => {
    try {
        const { limit = 50, offset = 0 } = req.query;
        
        const query = `
            SELECT 
                a.account_id,
                a.account_number,
                a.balance,
                a.available_balance,
                a.interest_rate,
                a.status,
                a.created_date,
                at.type_name as account_type,
                c.first_name || ' ' || c.last_name as customer_name,
                c.customer_code,
                b.branch_name
            FROM accounts a
            JOIN account_types at ON a.account_type_id = at.type_id
            JOIN customers c ON a.customer_id = c.customer_id
            JOIN branches b ON a.branch_id = b.branch_id
            ORDER BY a.created_date DESC
            OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY
        `;

        const result = await executeQuery(query, [parseInt(offset), parseInt(limit)]);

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
        console.error('Get accounts error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve accounts'
        });
    }
});

router.post('/create', async (req, res) => {
    try {
        const { customerId, accountTypeId, branchId, initialDeposit, createdBy } = req.body;
        
        if (!customerId || !accountTypeId || !branchId || !createdBy) {
            return res.status(400).json({
                error: 'Missing required fields: customerId, accountTypeId, branchId, createdBy'
            });
        }

        const binds = {
            p_customer_id: customerId,
            p_account_type_id: accountTypeId,
            p_branch_id: branchId,
            p_initial_deposit: initialDeposit || 0,
            p_created_by: createdBy,
            p_account_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
            p_account_number: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 20 }
        };

        const result = await executeProcedure(
            'create_account(:p_customer_id, :p_account_type_id, :p_branch_id, :p_initial_deposit, :p_created_by, :p_account_id, :p_account_number)',
            binds
        );

        res.status(201).json({
            success: true,
            message: 'Account created successfully',
            data: {
                accountId: result.outBinds.p_account_id,
                accountNumber: result.outBinds.p_account_number
            }
        });
    } catch (error) {
        console.error('Create account error:', error);
        res.status(500).json({
            error: error.message || 'Failed to create account'
        });
    }
});

router.post('/deposit', async (req, res) => {
    try {
        const { accountNumber, amount, description, processedBy, branchId } = req.body;
        
        if (!accountNumber || !amount || !processedBy || !branchId) {
            return res.status(400).json({
                error: 'Missing required fields: accountNumber, amount, processedBy, branchId'
            });
        }

        const binds = {
            p_account_number: accountNumber,
            p_amount: amount,
            p_description: description || null,
            p_processed_by: processedBy,
            p_branch_id: branchId,
            p_transaction_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
        };

        const result = await executeProcedure(
            'deposit_money(:p_account_number, :p_amount, :p_description, :p_processed_by, :p_branch_id, :p_transaction_id)',
            binds
        );

        res.json({
            success: true,
            message: 'Deposit completed successfully',
            data: {
                transactionId: result.outBinds.p_transaction_id
            }
        });
    } catch (error) {
        console.error('Deposit error:', error);
        res.status(500).json({
            error: error.message || 'Failed to process deposit'
        });
    }
});

router.post('/withdraw', async (req, res) => {
    try {
        const { accountNumber, amount, description, processedBy, branchId } = req.body;
        
        if (!accountNumber || !amount || !processedBy || !branchId) {
            return res.status(400).json({
                error: 'Missing required fields: accountNumber, amount, processedBy, branchId'
            });
        }

        const binds = {
            p_account_number: accountNumber,
            p_amount: amount,
            p_description: description || null,
            p_processed_by: processedBy,
            p_branch_id: branchId,
            p_transaction_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
        };

        const result = await executeProcedure(
            'withdraw_money(:p_account_number, :p_amount, :p_description, :p_processed_by, :p_branch_id, :p_transaction_id)',
            binds
        );

        res.json({
            success: true,
            message: 'Withdrawal completed successfully',
            data: {
                transactionId: result.outBinds.p_transaction_id
            }
        });
    } catch (error) {
        console.error('Withdrawal error:', error);
        res.status(500).json({
            error: error.message || 'Failed to process withdrawal'
        });
    }
});

router.post('/transfer', async (req, res) => {
    try {
        const { fromAccountNumber, toAccountNumber, amount, description, processedBy, branchId } = req.body;
        
        if (!fromAccountNumber || !toAccountNumber || !amount || !processedBy || !branchId) {
            return res.status(400).json({
                error: 'Missing required fields: fromAccountNumber, toAccountNumber, amount, processedBy, branchId'
            });
        }

        const binds = {
            p_from_account_number: fromAccountNumber,
            p_to_account_number: toAccountNumber,
            p_amount: amount,
            p_description: description || null,
            p_processed_by: processedBy,
            p_branch_id: branchId,
            p_from_transaction_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
            p_to_transaction_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
        };

        const result = await executeProcedure(
            'transfer_money(:p_from_account_number, :p_to_account_number, :p_amount, :p_description, :p_processed_by, :p_branch_id, :p_from_transaction_id, :p_to_transaction_id)',
            binds
        );

        res.json({
            success: true,
            message: 'Transfer completed successfully',
            data: {
                fromTransactionId: result.outBinds.p_from_transaction_id,
                toTransactionId: result.outBinds.p_to_transaction_id
            }
        });
    } catch (error) {
        console.error('Transfer error:', error);
        res.status(500).json({
            error: error.message || 'Failed to process transfer'
        });
    }
});

router.get('/:accountNumber', async (req, res) => {
    try {
        const { accountNumber } = req.params;
        
        const query = `
            SELECT 
                a.account_id,
                a.account_number,
                a.balance,
                a.available_balance,
                a.interest_rate,
                a.status,
                a.created_date,
                at.type_name as account_type,
                c.first_name || ' ' || c.last_name as customer_name,
                c.customer_code,
                b.branch_name
            FROM accounts a
            JOIN account_types at ON a.account_type_id = at.type_id
            JOIN customers c ON a.customer_id = c.customer_id
            JOIN branches b ON a.branch_id = b.branch_id
            WHERE a.account_number = :accountNumber
        `;

        const result = await executeQuery(query, [accountNumber]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({
                error: 'Account not found'
            });
        }

        res.json({
            success: true,
            data: result.rows[0]
        });
    } catch (error) {
        console.error('Get account error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve account'
        });
    }
});

router.get('/:accountNumber/transactions', async (req, res) => {
    try {
        const { accountNumber } = req.params;
        const { limit = 50, offset = 0 } = req.query;
        
        const query = `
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
                e.first_name || ' ' || e.last_name as processed_by
            FROM transactions t
            JOIN accounts a ON t.account_id = a.account_id
            LEFT JOIN employees e ON t.processed_by = e.employee_id
            WHERE a.account_number = :accountNumber
            ORDER BY t.transaction_date DESC, t.transaction_id DESC
            OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY
        `;

        const result = await executeQuery(query, [accountNumber, parseInt(offset), parseInt(limit)]);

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
        console.error('Get account transactions error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve transactions'
        });
    }
});

router.get('/customer/:customerId', async (req, res) => {
    try {
        const { customerId } = req.params;
        
        const query = `
            SELECT 
                a.account_id,
                a.account_number,
                a.balance,
                a.available_balance,
                a.status,
                a.created_date,
                at.type_name as account_type,
                b.branch_name
            FROM accounts a
            JOIN account_types at ON a.account_type_id = at.type_id
            JOIN branches b ON a.branch_id = b.branch_id
            WHERE a.customer_id = :customerId
            ORDER BY a.created_date DESC
        `;

        const result = await executeQuery(query, [customerId]);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Get customer accounts error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve customer accounts'
        });
    }
});

module.exports = router;
