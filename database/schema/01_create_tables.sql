-- Banking Management System - Database Schema
-- Oracle Database Implementation
-- Created for CSE 4410 - Database Management Systems II

-- Drop existing tables if they exist (for clean setup)
DROP TABLE audit_log CASCADE CONSTRAINTS;
DROP TABLE loan_payments CASCADE CONSTRAINTS;
DROP TABLE loans CASCADE CONSTRAINTS;
DROP TABLE transactions CASCADE CONSTRAINTS;
DROP TABLE accounts CASCADE CONSTRAINTS;
DROP TABLE customers CASCADE CONSTRAINTS;
DROP TABLE employees CASCADE CONSTRAINTS;
DROP TABLE branches CASCADE CONSTRAINTS;
DROP TABLE account_types CASCADE CONSTRAINTS;
DROP TABLE loan_types CASCADE CONSTRAINTS;

-- Drop sequences if they exist
DROP SEQUENCE customer_seq;
DROP SEQUENCE employee_seq;
DROP SEQUENCE branch_seq;
DROP SEQUENCE account_seq;
DROP SEQUENCE transaction_seq;
DROP SEQUENCE loan_seq;
DROP SEQUENCE payment_seq;
DROP SEQUENCE audit_seq;

-- Create sequences for primary keys
CREATE SEQUENCE customer_seq START WITH 1001 INCREMENT BY 1;
CREATE SEQUENCE employee_seq START WITH 2001 INCREMENT BY 1;
CREATE SEQUENCE branch_seq START WITH 3001 INCREMENT BY 1;
CREATE SEQUENCE account_seq START WITH 4001 INCREMENT BY 1;
CREATE SEQUENCE transaction_seq START WITH 5001 INCREMENT BY 1;
CREATE SEQUENCE loan_seq START WITH 6001 INCREMENT BY 1;
CREATE SEQUENCE payment_seq START WITH 7001 INCREMENT BY 1;
CREATE SEQUENCE audit_seq START WITH 8001 INCREMENT BY 1;

-- Create Account Types lookup table
CREATE TABLE account_types (
    type_id NUMBER(2) PRIMARY KEY,
    type_name VARCHAR2(20) NOT NULL UNIQUE,
    description VARCHAR2(100),
    min_balance NUMBER(10,2) DEFAULT 0,
    interest_rate NUMBER(5,4) DEFAULT 0,
    created_date DATE DEFAULT SYSDATE
) TABLESPACE banking_data;

-- Create Loan Types lookup table
CREATE TABLE loan_types (
    type_id NUMBER(2) PRIMARY KEY,
    type_name VARCHAR2(30) NOT NULL UNIQUE,
    description VARCHAR2(100),
    interest_rate NUMBER(5,4) NOT NULL,
    max_amount NUMBER(12,2),
    max_term_months NUMBER(3),
    created_date DATE DEFAULT SYSDATE
) TABLESPACE banking_data;

-- Create Branches table
CREATE TABLE branches (
    branch_id NUMBER(10) PRIMARY KEY,
    branch_code VARCHAR2(10) NOT NULL UNIQUE,
    branch_name VARCHAR2(100) NOT NULL,
    address VARCHAR2(200) NOT NULL,
    city VARCHAR2(50) NOT NULL,
    state VARCHAR2(50),
    postal_code VARCHAR2(10),
    phone VARCHAR2(15),
    email VARCHAR2(100),
    manager_name VARCHAR2(100),
    created_date DATE DEFAULT SYSDATE,
    status VARCHAR2(10) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE'))
) TABLESPACE banking_data;

-- Create Employees table
CREATE TABLE employees (
    employee_id NUMBER(10) PRIMARY KEY,
    employee_code VARCHAR2(15) NOT NULL UNIQUE,
    first_name VARCHAR2(50) NOT NULL,
    last_name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) NOT NULL UNIQUE,
    phone VARCHAR2(15),
    address VARCHAR2(200),
    city VARCHAR2(50),
    state VARCHAR2(50),
    postal_code VARCHAR2(10),
    hire_date DATE DEFAULT SYSDATE,
    salary NUMBER(10,2),
    position VARCHAR2(50),
    department VARCHAR2(50),
    branch_id NUMBER(10),
    manager_id NUMBER(10),
    status VARCHAR2(10) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'TERMINATED')),
    created_date DATE DEFAULT SYSDATE,
    updated_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_emp_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
) TABLESPACE banking_data;

-- Create Customers table
CREATE TABLE customers (
    customer_id NUMBER(10) PRIMARY KEY,
    customer_code VARCHAR2(15) NOT NULL UNIQUE,
    first_name VARCHAR2(50) NOT NULL,
    last_name VARCHAR2(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR2(1) CHECK (gender IN ('M', 'F', 'O')),
    email VARCHAR2(100) NOT NULL UNIQUE,
    phone VARCHAR2(15) NOT NULL,
    address VARCHAR2(200) NOT NULL,
    city VARCHAR2(50) NOT NULL,
    state VARCHAR2(50),
    postal_code VARCHAR2(10),
    national_id VARCHAR2(20) NOT NULL UNIQUE,
    occupation VARCHAR2(100),
    annual_income NUMBER(12,2),
    branch_id NUMBER(10) NOT NULL,
    created_by NUMBER(10),
    status VARCHAR2(10) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED')),
    created_date DATE DEFAULT SYSDATE,
    updated_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_cust_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT fk_cust_created_by FOREIGN KEY (created_by) REFERENCES employees(employee_id)
) TABLESPACE banking_data;

-- Create Accounts table
CREATE TABLE accounts (
    account_id NUMBER(10) PRIMARY KEY,
    account_number VARCHAR2(20) NOT NULL UNIQUE,
    customer_id NUMBER(10) NOT NULL,
    account_type_id NUMBER(2) NOT NULL,
    branch_id NUMBER(10) NOT NULL,
    balance NUMBER(15,2) DEFAULT 0 CHECK (balance >= 0),
    available_balance NUMBER(15,2) DEFAULT 0,
    interest_rate NUMBER(5,4) DEFAULT 0,
    last_interest_date DATE,
    overdraft_limit NUMBER(10,2) DEFAULT 0,
    created_by NUMBER(10),
    status VARCHAR2(10) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'CLOSED', 'FROZEN')),
    created_date DATE DEFAULT SYSDATE,
    updated_date DATE DEFAULT SYSDATE,
    closed_date DATE,
    CONSTRAINT fk_acc_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_acc_type FOREIGN KEY (account_type_id) REFERENCES account_types(type_id),
    CONSTRAINT fk_acc_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT fk_acc_created_by FOREIGN KEY (created_by) REFERENCES employees(employee_id)
) TABLESPACE banking_data;

-- Create Transactions table
CREATE TABLE transactions (
    transaction_id NUMBER(10) PRIMARY KEY,
    transaction_number VARCHAR2(20) NOT NULL UNIQUE,
    account_id NUMBER(10) NOT NULL,
    transaction_type VARCHAR2(20) NOT NULL CHECK (transaction_type IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER_IN', 'TRANSFER_OUT', 'INTEREST', 'FEE', 'LOAN_DISBURSEMENT', 'LOAN_PAYMENT')),
    amount NUMBER(15,2) NOT NULL CHECK (amount > 0),
    balance_before NUMBER(15,2) NOT NULL,
    balance_after NUMBER(15,2) NOT NULL,
    description VARCHAR2(200),
    reference_account_id NUMBER(10),
    reference_transaction_id NUMBER(10),
    processed_by NUMBER(10),
    branch_id NUMBER(10) NOT NULL,
    transaction_date DATE DEFAULT SYSDATE,
    status VARCHAR2(10) DEFAULT 'COMPLETED' CHECK (status IN ('PENDING', 'COMPLETED', 'FAILED', 'REVERSED')),
    created_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_trans_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    CONSTRAINT fk_trans_ref_account FOREIGN KEY (reference_account_id) REFERENCES accounts(account_id),
    CONSTRAINT fk_trans_processed_by FOREIGN KEY (processed_by) REFERENCES employees(employee_id),
    CONSTRAINT fk_trans_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
) TABLESPACE banking_transactions;

-- Create Loans table
CREATE TABLE loans (
    loan_id NUMBER(10) PRIMARY KEY,
    loan_number VARCHAR2(20) NOT NULL UNIQUE,
    customer_id NUMBER(10) NOT NULL,
    loan_type_id NUMBER(2) NOT NULL,
    account_id NUMBER(10), -- Disbursement account
    principal_amount NUMBER(12,2) NOT NULL CHECK (principal_amount > 0),
    interest_rate NUMBER(5,4) NOT NULL,
    term_months NUMBER(3) NOT NULL,
    monthly_payment NUMBER(10,2) NOT NULL,
    outstanding_balance NUMBER(12,2) NOT NULL,
    next_payment_date DATE,
    application_date DATE DEFAULT SYSDATE,
    approval_date DATE,
    disbursement_date DATE,
    maturity_date DATE,
    approved_by NUMBER(10),
    disbursed_by NUMBER(10),
    branch_id NUMBER(10) NOT NULL,
    purpose VARCHAR2(200),
    collateral_description VARCHAR2(500),
    status VARCHAR2(15) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'DISBURSED', 'ACTIVE', 'PAID_OFF', 'DEFAULTED', 'CLOSED')),
    created_date DATE DEFAULT SYSDATE,
    updated_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_loan_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_loan_type FOREIGN KEY (loan_type_id) REFERENCES loan_types(type_id),
    CONSTRAINT fk_loan_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    CONSTRAINT fk_loan_approved_by FOREIGN KEY (approved_by) REFERENCES employees(employee_id),
    CONSTRAINT fk_loan_disbursed_by FOREIGN KEY (disbursed_by) REFERENCES employees(employee_id),
    CONSTRAINT fk_loan_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
) TABLESPACE banking_data;

-- Create Loan Payments table
CREATE TABLE loan_payments (
    payment_id NUMBER(10) PRIMARY KEY,
    loan_id NUMBER(10) NOT NULL,
    payment_number NUMBER(3) NOT NULL,
    payment_date DATE DEFAULT SYSDATE,
    due_date DATE NOT NULL,
    principal_amount NUMBER(10,2) NOT NULL CHECK (principal_amount >= 0),
    interest_amount NUMBER(10,2) NOT NULL CHECK (interest_amount >= 0),
    total_amount NUMBER(10,2) NOT NULL CHECK (total_amount > 0),
    late_fee NUMBER(8,2) DEFAULT 0,
    payment_method VARCHAR2(20) DEFAULT 'ACCOUNT_DEBIT' CHECK (payment_method IN ('CASH', 'CHECK', 'ACCOUNT_DEBIT', 'ONLINE', 'CARD')),
    transaction_id NUMBER(10),
    processed_by NUMBER(10),
    status VARCHAR2(10) DEFAULT 'COMPLETED' CHECK (status IN ('PENDING', 'COMPLETED', 'FAILED', 'REVERSED')),
    created_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_payment_loan FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    CONSTRAINT fk_payment_transaction FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id),
    CONSTRAINT fk_payment_processed_by FOREIGN KEY (processed_by) REFERENCES employees(employee_id),
    CONSTRAINT uk_loan_payment_number UNIQUE (loan_id, payment_number)
) TABLESPACE banking_data;

-- Create Audit Log table for tracking all database changes
CREATE TABLE audit_log (
    audit_id NUMBER(10) PRIMARY KEY,
    table_name VARCHAR2(50) NOT NULL,
    operation VARCHAR2(10) NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    record_id VARCHAR2(20) NOT NULL,
    old_values CLOB,
    new_values CLOB,
    changed_by NUMBER(10),
    change_date DATE DEFAULT SYSDATE,
    ip_address VARCHAR2(45),
    session_id VARCHAR2(100),
    CONSTRAINT fk_audit_changed_by FOREIGN KEY (changed_by) REFERENCES employees(employee_id)
) TABLESPACE banking_data;

-- Create indexes for better performance
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_phone ON customers(phone);
CREATE INDEX idx_customers_national_id ON customers(national_id);
CREATE INDEX idx_accounts_customer ON accounts(customer_id);
CREATE INDEX idx_accounts_number ON accounts(account_number);
CREATE INDEX idx_transactions_account ON transactions(account_id);
CREATE INDEX idx_transactions_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_type ON transactions(transaction_type);
CREATE INDEX idx_loans_customer ON loans(customer_id);
CREATE INDEX idx_loans_status ON loans(status);
CREATE INDEX idx_loan_payments_loan ON loan_payments(loan_id);
CREATE INDEX idx_loan_payments_date ON loan_payments(payment_date);
CREATE INDEX idx_audit_table_operation ON audit_log(table_name, operation);
CREATE INDEX idx_audit_date ON audit_log(change_date);

COMMIT;
