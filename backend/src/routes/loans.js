const express = require('express');
const { executeQuery, executeProcedure, oracledb } = require('../config/database');
const router = express.Router();

router.post('/apply', async (req, res) => {
    try {
        const { customerId, loanTypeId, principalAmount, termMonths, accountId, purpose, collateralDescription, branchId } = req.body;
        
        if (!customerId || !loanTypeId || !principalAmount || !termMonths || !accountId || !branchId) {
            return res.status(400).json({
                error: 'Missing required fields'
            });
        }

        const binds = {
            p_customer_id: customerId,
            p_loan_type_id: loanTypeId,
            p_principal_amount: principalAmount,
            p_term_months: termMonths,
            p_account_id: accountId,
            p_purpose: purpose,
            p_collateral_description: collateralDescription || null,
            p_branch_id: branchId,
            p_loan_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
            p_loan_number: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 20 }
        };

        const result = await executeProcedure(
            'apply_for_loan(:p_customer_id, :p_loan_type_id, :p_principal_amount, :p_term_months, :p_account_id, :p_purpose, :p_collateral_description, :p_branch_id, :p_loan_id, :p_loan_number)',
            binds
        );

        res.status(201).json({
            success: true,
            message: 'Loan application submitted successfully',
            data: {
                loanId: result.outBinds.p_loan_id,
                loanNumber: result.outBinds.p_loan_number
            }
        });
    } catch (error) {
        console.error('Apply for loan error:', error);
        res.status(500).json({
            error: error.message || 'Failed to submit loan application'
        });
    }
});

router.post('/:loanId/approve', async (req, res) => {
    try {
        const { loanId } = req.params;
        const { approvedBy } = req.body;
        
        if (!approvedBy) {
            return res.status(400).json({
                error: 'Missing required field: approvedBy'
            });
        }

        const binds = {
            p_loan_id: parseInt(loanId),
            p_approved_by: approvedBy
        };

        await executeProcedure('approve_loan(:p_loan_id, :p_approved_by)', binds);

        res.json({
            success: true,
            message: 'Loan approved successfully'
        });
    } catch (error) {
        console.error('Approve loan error:', error);
        res.status(500).json({
            error: error.message || 'Failed to approve loan'
        });
    }
});

router.post('/:loanId/disburse', async (req, res) => {
    try {
        const { loanId } = req.params;
        const { disbursedBy, branchId } = req.body;
        
        if (!disbursedBy || !branchId) {
            return res.status(400).json({
                error: 'Missing required fields: disbursedBy, branchId'
            });
        }

        const binds = {
            p_loan_id: parseInt(loanId),
            p_disbursed_by: disbursedBy,
            p_branch_id: branchId,
            p_transaction_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
        };

        const result = await executeProcedure(
            'disburse_loan(:p_loan_id, :p_disbursed_by, :p_branch_id, :p_transaction_id)',
            binds
        );

        res.json({
            success: true,
            message: 'Loan disbursed successfully',
            data: {
                transactionId: result.outBinds.p_transaction_id
            }
        });
    } catch (error) {
        console.error('Disburse loan error:', error);
        res.status(500).json({
            error: error.message || 'Failed to disburse loan'
        });
    }
});

router.post('/:loanId/payment', async (req, res) => {
    try {
        const { loanId } = req.params;
        const { paymentAmount, paymentMethod, processedBy } = req.body;
        
        if (!paymentAmount || !processedBy) {
            return res.status(400).json({
                error: 'Missing required fields: paymentAmount, processedBy'
            });
        }

        const binds = {
            p_loan_id: parseInt(loanId),
            p_payment_amount: paymentAmount,
            p_payment_method: paymentMethod || 'ACCOUNT_DEBIT',
            p_processed_by: processedBy,
            p_transaction_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
            p_payment_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
        };

        const result = await executeProcedure(
            'make_loan_payment(:p_loan_id, :p_payment_amount, :p_payment_method, :p_processed_by, :p_transaction_id, :p_payment_id)',
            binds
        );

        res.json({
            success: true,
            message: 'Loan payment processed successfully',
            data: {
                transactionId: result.outBinds.p_transaction_id,
                paymentId: result.outBinds.p_payment_id
            }
        });
    } catch (error) {
        console.error('Loan payment error:', error);
        res.status(500).json({
            error: error.message || 'Failed to process loan payment'
        });
    }
});

router.get('/', async (req, res) => {
    try {
        const { limit = 50, offset = 0, customerId, status } = req.query;
        
        let query = `
            SELECT 
                l.loan_id,
                l.loan_number,
                c.first_name || ' ' || c.last_name as customer_name,
                lt.type_name as loan_type,
                l.principal_amount,
                l.outstanding_balance,
                l.monthly_payment,
                l.interest_rate,
                l.term_months,
                l.status,
                l.application_date,
                l.approval_date,
                l.disbursement_date,
                l.next_payment_date,
                b.branch_name
            FROM loans l
            JOIN customers c ON l.customer_id = c.customer_id
            JOIN loan_types lt ON l.loan_type_id = lt.type_id
            JOIN branches b ON l.branch_id = b.branch_id
            WHERE 1=1
        `;
        
        const binds = [];
        
        if (customerId) {
            query += ` AND l.customer_id = :customerId`;
            binds.push(parseInt(customerId));
        }
        
        if (status) {
            query += ` AND l.status = :status`;
            binds.push(status);
        }
        
        query += ` ORDER BY l.application_date DESC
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
        console.error('Get loans error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve loans'
        });
    }
});

router.get('/:loanId', async (req, res) => {
    try {
        const { loanId } = req.params;
        
        const query = `
            SELECT 
                l.*,
                c.first_name || ' ' || c.last_name as customer_name,
                lt.type_name as loan_type,
                b.branch_name,
                a.account_number,
                approved_emp.first_name || ' ' || approved_emp.last_name as approved_by_name,
                disbursed_emp.first_name || ' ' || disbursed_emp.last_name as disbursed_by_name
            FROM loans l
            JOIN customers c ON l.customer_id = c.customer_id
            JOIN loan_types lt ON l.loan_type_id = lt.type_id
            JOIN branches b ON l.branch_id = b.branch_id
            LEFT JOIN accounts a ON l.account_id = a.account_id
            LEFT JOIN employees approved_emp ON l.approved_by = approved_emp.employee_id
            LEFT JOIN employees disbursed_emp ON l.disbursed_by = disbursed_emp.employee_id
            WHERE l.loan_id = :loanId
        `;

        const result = await executeQuery(query, [loanId]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({
                error: 'Loan not found'
            });
        }

        res.json({
            success: true,
            data: result.rows[0]
        });
    } catch (error) {
        console.error('Get loan error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve loan'
        });
    }
});

router.get('/:loanId/payments', async (req, res) => {
    try {
        const { loanId } = req.params;
        
        const query = `
            SELECT 
                lp.*,
                e.first_name || ' ' || e.last_name as processed_by_name,
                t.transaction_number
            FROM loan_payments lp
            LEFT JOIN employees e ON lp.processed_by = e.employee_id
            LEFT JOIN transactions t ON lp.transaction_id = t.transaction_id
            WHERE lp.loan_id = :loanId
            ORDER BY lp.payment_date DESC
        `;

        const result = await executeQuery(query, [loanId]);

        res.json({
            success: true,
            data: result.rows
        });
    } catch (error) {
        console.error('Get loan payments error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve loan payments'
        });
    }
});

module.exports = router;
