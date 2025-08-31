CREATE OR REPLACE FUNCTION calculate_monthly_payment(
    p_principal IN NUMBER,
    p_annual_rate IN NUMBER,
    p_months IN NUMBER
) RETURN NUMBER AS
    v_monthly_rate NUMBER;
    v_payment NUMBER;
BEGIN
    IF p_months = 0 OR p_annual_rate = 0 THEN
        RETURN p_principal / p_months;
    END IF;
    
    v_monthly_rate := p_annual_rate / 12;
    
    v_payment := p_principal * (v_monthly_rate * POWER(1 + v_monthly_rate, p_months)) / 
                  (POWER(1 + v_monthly_rate, p_months) - 1);
    
    RETURN ROUND(v_payment, 2);
END;
/

CREATE OR REPLACE PROCEDURE apply_for_loan(
    p_customer_id IN NUMBER,
    p_loan_type_id IN NUMBER,
    p_principal_amount IN NUMBER,
    p_term_months IN NUMBER,
    p_account_id IN NUMBER,
    p_purpose IN VARCHAR2,
    p_collateral_description IN VARCHAR2 DEFAULT NULL,
    p_branch_id IN NUMBER,
    p_loan_id OUT NUMBER,
    p_loan_number OUT VARCHAR2
) AS
    v_max_amount NUMBER(12,2);
    v_max_term NUMBER(3);
    v_interest_rate NUMBER(5,4);
    v_monthly_payment NUMBER(10,2);
    v_loan_number VARCHAR2(20);
BEGIN
    SELECT interest_rate, max_amount, max_term_months
    INTO v_interest_rate, v_max_amount, v_max_term
    FROM loan_types
    WHERE type_id = p_loan_type_id;
    
    IF p_principal_amount > v_max_amount THEN
        RAISE_APPLICATION_ERROR(-20014, 'Loan amount exceeds maximum allowed: ' || v_max_amount);
    END IF;
    
    IF p_term_months > v_max_term THEN
        RAISE_APPLICATION_ERROR(-20015, 'Loan term exceeds maximum allowed: ' || v_max_term || ' months');
    END IF;
    
    v_monthly_payment := calculate_monthly_payment(p_principal_amount, v_interest_rate, p_term_months);
    
    SELECT loan_seq.NEXTVAL INTO p_loan_id FROM dual;
    v_loan_number := 'LOAN' || LPAD(p_customer_id, 3, '0') || LPAD(p_loan_id, 6, '0');
    
    INSERT INTO loans (
        loan_id, loan_number, customer_id, loan_type_id, account_id,
        principal_amount, interest_rate, term_months, monthly_payment,
        outstanding_balance, purpose, collateral_description, branch_id
    ) VALUES (
        p_loan_id, v_loan_number, p_customer_id, p_loan_type_id, p_account_id,
        p_principal_amount, v_interest_rate, p_term_months, v_monthly_payment,
        p_principal_amount, p_purpose, p_collateral_description, p_branch_id
    );
    
    p_loan_number := v_loan_number;
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20016, 'Invalid loan type');
END;
/

CREATE OR REPLACE PROCEDURE approve_loan(
    p_loan_id IN NUMBER,
    p_approved_by IN NUMBER
) AS
    v_loan_status VARCHAR2(15);
BEGIN
    SELECT status INTO v_loan_status
    FROM loans
    WHERE loan_id = p_loan_id;
    
    IF v_loan_status != 'PENDING' THEN
        RAISE_APPLICATION_ERROR(-20017, 'Loan is not in pending status');
    END IF;
    
    UPDATE loans
    SET status = 'APPROVED',
        approval_date = SYSDATE,
        approved_by = p_approved_by,
        updated_date = SYSDATE
    WHERE loan_id = p_loan_id;
    
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20018, 'Loan not found');
END;
/

CREATE OR REPLACE PROCEDURE disburse_loan(
    p_loan_id IN NUMBER,
    p_disbursed_by IN NUMBER,
    p_branch_id IN NUMBER,
    p_transaction_id OUT NUMBER
) AS
    v_loan_status VARCHAR2(15);
    v_account_id NUMBER(10);
    v_principal_amount NUMBER(12,2);
    v_current_balance NUMBER(15,2);
    v_new_balance NUMBER(15,2);
    v_transaction_number VARCHAR2(20);
    v_loan_number VARCHAR2(20);
BEGIN
    SELECT status, account_id, principal_amount, loan_number
    INTO v_loan_status, v_account_id, v_principal_amount, v_loan_number
    FROM loans
    WHERE loan_id = p_loan_id;
    
    IF v_loan_status != 'APPROVED' THEN
        RAISE_APPLICATION_ERROR(-20019, 'Loan must be approved before disbursement');
    END IF;
    
    SELECT balance INTO v_current_balance
    FROM accounts
    WHERE account_id = v_account_id;
    
    v_new_balance := v_current_balance + v_principal_amount;
    
    SELECT transaction_seq.NEXTVAL INTO p_transaction_id FROM dual;
    v_transaction_number := 'TXN' || LPAD(p_transaction_id, 10, '0');
    
    UPDATE accounts
    SET balance = v_new_balance,
        available_balance = v_new_balance,
        updated_date = SYSDATE
    WHERE account_id = v_account_id;
    
    INSERT INTO transactions (
        transaction_id, transaction_number, account_id, transaction_type,
        amount, balance_before, balance_after, description, processed_by, branch_id
    ) VALUES (
        p_transaction_id, v_transaction_number, v_account_id, 'LOAN_DISBURSEMENT',
        v_principal_amount, v_current_balance, v_new_balance,
        'Loan disbursement - ' || v_loan_number, p_disbursed_by, p_branch_id
    );
    
    UPDATE loans
    SET status = 'DISBURSED',
        disbursement_date = SYSDATE,
        disbursed_by = p_disbursed_by,
        next_payment_date = ADD_MONTHS(SYSDATE, 1),
        maturity_date = ADD_MONTHS(SYSDATE, (SELECT term_months FROM loans WHERE loan_id = p_loan_id)),
        updated_date = SYSDATE
    WHERE loan_id = p_loan_id;
    
    UPDATE loans
    SET status = 'ACTIVE'
    WHERE loan_id = p_loan_id;
    
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20020, 'Loan or account not found');
END;
/

CREATE OR REPLACE PROCEDURE make_loan_payment(
    p_loan_id IN NUMBER,
    p_payment_amount IN NUMBER,
    p_payment_method IN VARCHAR2 DEFAULT 'ACCOUNT_DEBIT',
    p_processed_by IN NUMBER,
    p_transaction_id OUT NUMBER,
    p_payment_id OUT NUMBER
) AS
    v_loan_status VARCHAR2(15);
    v_outstanding_balance NUMBER(12,2);
    v_monthly_payment NUMBER(10,2);
    v_interest_rate NUMBER(5,4);
    v_account_id NUMBER(10);
    v_current_balance NUMBER(15,2);
    v_new_balance NUMBER(15,2);
    v_payment_number NUMBER(3);
    v_principal_portion NUMBER(10,2);
    v_interest_portion NUMBER(10,2);
    v_next_payment_date DATE;
    v_transaction_number VARCHAR2(20);
    v_loan_number VARCHAR2(20);
BEGIN
    SELECT status, outstanding_balance, monthly_payment, interest_rate, 
           account_id, next_payment_date, loan_number
    INTO v_loan_status, v_outstanding_balance, v_monthly_payment, v_interest_rate,
         v_account_id, v_next_payment_date, v_loan_number
    FROM loans
    WHERE loan_id = p_loan_id;
    
    IF v_loan_status NOT IN ('ACTIVE', 'DISBURSED') THEN
        RAISE_APPLICATION_ERROR(-20021, 'Loan is not active');
    END IF;
    
    IF p_payment_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20022, 'Payment amount must be positive');
    END IF;
    
    SELECT NVL(MAX(payment_number), 0) + 1
    INTO v_payment_number
    FROM loan_payments
    WHERE loan_id = p_loan_id;
    
    v_interest_portion := v_outstanding_balance * (v_interest_rate / 12);
    v_principal_portion := p_payment_amount - v_interest_portion;
    
    IF v_principal_portion < 0 THEN
        v_principal_portion := 0;
        v_interest_portion := p_payment_amount;
    END IF;
    
    IF p_payment_method = 'ACCOUNT_DEBIT' THEN
        SELECT balance INTO v_current_balance
        FROM accounts
        WHERE account_id = v_account_id;
        
        IF v_current_balance < p_payment_amount THEN
            RAISE_APPLICATION_ERROR(-20023, 'Insufficient funds in account');
        END IF;
        
        v_new_balance := v_current_balance - p_payment_amount;
        
        SELECT transaction_seq.NEXTVAL INTO p_transaction_id FROM dual;
        v_transaction_number := 'TXN' || LPAD(p_transaction_id, 10, '0');
        
        UPDATE accounts
        SET balance = v_new_balance,
            available_balance = v_new_balance,
            updated_date = SYSDATE
        WHERE account_id = v_account_id;
        
        INSERT INTO transactions (
            transaction_id, transaction_number, account_id, transaction_type,
            amount, balance_before, balance_after, description, processed_by, branch_id
        ) VALUES (
            p_transaction_id, v_transaction_number, v_account_id, 'LOAN_PAYMENT',
            p_payment_amount, v_current_balance, v_new_balance,
            'Loan payment - ' || v_loan_number, p_processed_by,
            (SELECT branch_id FROM loans WHERE loan_id = p_loan_id)
        );
    END IF;
    
    SELECT payment_seq.NEXTVAL INTO p_payment_id FROM dual;
    
    INSERT INTO loan_payments (
        payment_id, loan_id, payment_number, due_date,
        principal_amount, interest_amount, total_amount,
        payment_method, transaction_id, processed_by
    ) VALUES (
        p_payment_id, p_loan_id, v_payment_number, v_next_payment_date,
        v_principal_portion, v_interest_portion, p_payment_amount,
        p_payment_method, p_transaction_id, p_processed_by
    );
    
    UPDATE loans
    SET outstanding_balance = outstanding_balance - v_principal_portion,
        next_payment_date = ADD_MONTHS(v_next_payment_date, 1),
        updated_date = SYSDATE
    WHERE loan_id = p_loan_id;
    
    UPDATE loans
    SET status = CASE 
        WHEN outstanding_balance - v_principal_portion <= 0 THEN 'PAID_OFF'
        ELSE status
    END
    WHERE loan_id = p_loan_id;
    
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20024, 'Loan not found');
END;
/

CREATE OR REPLACE FUNCTION calculate_monthly_payment(
    p_principal IN NUMBER,
    p_annual_rate IN NUMBER,
    p_months IN NUMBER
) RETURN NUMBER AS
    v_monthly_rate NUMBER;
    v_payment NUMBER;
BEGIN
    IF p_months = 0 OR p_annual_rate = 0 THEN
        RETURN p_principal / p_months;
    END IF;
    
    v_monthly_rate := p_annual_rate / 12;
    
    v_payment := p_principal * (v_monthly_rate * POWER(1 + v_monthly_rate, p_months)) / 
                  (POWER(1 + v_monthly_rate, p_months) - 1);
    
    RETURN ROUND(v_payment, 2);
END;
/
