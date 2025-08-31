const express = require('express');
const { executeQuery } = require('../config/database');
const router = express.Router();

router.post('/create', async (req, res) => {
    try {
        const {
            customerCode, firstName, lastName, dateOfBirth, gender,
            email, phone, address, city, state, postalCode,
            nationalId, occupation, annualIncome, branchId, createdBy
        } = req.body;
        
        if (!firstName || !lastName || !email || !phone || !nationalId || !branchId) {
            return res.status(400).json({
                error: 'Missing required fields'
            });
        }

        const query = `
            INSERT INTO customers (
                customer_id, customer_code, first_name, last_name, date_of_birth,
                gender, email, phone, address, city, state, postal_code,
                national_id, occupation, annual_income, branch_id, created_by
            ) VALUES (
                customer_seq.NEXTVAL, :customerCode, :firstName, :lastName, :dateOfBirth,
                :gender, :email, :phone, :address, :city, :state, :postalCode,
                :nationalId, :occupation, :annualIncome, :branchId, :createdBy
            )
        `;

        await executeQuery(query, {
            customerCode, firstName, lastName, dateOfBirth: new Date(dateOfBirth),
            gender, email, phone, address, city, state, postalCode,
            nationalId, occupation, annualIncome, branchId, createdBy
        });

        res.status(201).json({
            success: true,
            message: 'Customer created successfully'
        });
    } catch (error) {
        console.error('Create customer error:', error);
        res.status(500).json({
            error: error.message || 'Failed to create customer'
        });
    }
});

router.get('/:customerId', async (req, res) => {
    try {
        const { customerId } = req.params;
        
        const query = `
            SELECT 
                c.*,
                b.branch_name,
                e.first_name || ' ' || e.last_name as created_by_name
            FROM customers c
            JOIN branches b ON c.branch_id = b.branch_id
            LEFT JOIN employees e ON c.created_by = e.employee_id
            WHERE c.customer_id = :customerId
        `;

        const result = await executeQuery(query, [customerId]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({
                error: 'Customer not found'
            });
        }

        res.json({
            success: true,
            data: result.rows[0]
        });
    } catch (error) {
        console.error('Get customer error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve customer'
        });
    }
});

router.get('/', async (req, res) => {
    try {
        const { limit = 50, offset = 0, search } = req.query;
        
        let query = `
            SELECT 
                c.customer_id,
                c.customer_code,
                c.first_name || ' ' || c.last_name as customer_name,
                c.email,
                c.phone,
                c.status,
                c.created_date,
                b.branch_name
            FROM customers c
            JOIN branches b ON c.branch_id = b.branch_id
        `;
        
        const binds = [];
        
        if (search) {
            query += ` WHERE (UPPER(c.first_name) LIKE UPPER(:search) 
                       OR UPPER(c.last_name) LIKE UPPER(:search)
                       OR UPPER(c.email) LIKE UPPER(:search)
                       OR c.phone LIKE :search
                       OR c.customer_code LIKE :search)`;
            binds.push(`%${search}%`);
        }
        
        query += ` ORDER BY c.created_date DESC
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
        console.error('Get customers error:', error);
        res.status(500).json({
            error: error.message || 'Failed to retrieve customers'
        });
    }
});

module.exports = router;
