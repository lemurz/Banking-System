CREATE OR REPLACE PROCEDURE create_account(
    p_customer_id IN NUMBER,
    p_account_type_id IN NUMBER,
    p_branch_id IN NUMBER,
    p_initial_deposit IN NUMBER DEFAULT 0,
    p_created_by IN NUMBER,
    p_account_id OUT NUMBER,
    p_account_number OUT VARCHAR2
) AS
    v_min_balance NUMBER(10,2);
    v_interest_rate NUMBER(5,4);
    v_account_number VARCHAR2(20);
BEGIN
    SELECT min_balance, interest_rate 
    INTO v_min_balance, v_interest_rate
    FROM account_types 
    WHERE type_id = p_account_type_id;
    
    IF p_initial_deposit < v_min_balance THEN
        RAISE_APPLICATION_ERROR(-20001, 'Initial deposit must be at least ' || v_min_balance);
    END IF;
    
    SELECT account_seq.NEXTVAL INTO p_account_id FROM dual;
    
    v_account_number := 'ACC' || LPAD(p_customer_id, 3, '0') || LPAD(p_account_id, 9, '0');
    
    INSERT INTO accounts (
        account_id, account_number, customer_id, account_type_id, 
        branch_id, balance, available_balance, interest_rate, created_by
    ) VALUES (
        p_account_id, v_account_number, p_customer_id, p_account_type_id,
        p_branch_id, p_initial_deposit, p_initial_deposit, v_interest_rate, p_created_by
    );
    
    IF p_initial_deposit > 0 THEN
        INSERT INTO transactions (
            transaction_id, transaction_number, account_id, transaction_type,
            amount, balance_before, balance_after, description, processed_by, branch_id
        ) VALUES (
            transaction_seq.NEXTVAL, 'TXN' || LPAD(transaction_seq.CURRVAL, 10, '0'),
            p_account_id, 'DEPOSIT', p_initial_deposit, 0, p_initial_deposit,
            'Initial deposit', p_created_by, p_branch_id
        );
    END IF;
    
    p_account_number := v_account_number;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE deposit_money(
    p_account_number IN VARCHAR2,
    p_amount IN NUMBER,
    p_description IN VARCHAR2 DEFAULT NULL,
    p_processed_by IN NUMBER,
    p_branch_id IN NUMBER,
    p_transaction_id OUT NUMBER
) AS
    v_account_id NUMBER(10);
    v_current_balance NUMBER(15,2);
    v_new_balance NUMBER(15,2);
    v_transaction_number VARCHAR2(20);
    v_account_status VARCHAR2(10);
BEGIN
    IF p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Deposit amount must be positive');
    END IF;
    
    SELECT account_id, balance, status
    INTO v_account_id, v_current_balance, v_account_status
    FROM accounts 
    WHERE account_number = p_account_number;
    
    IF v_account_status != 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20003, 'Account is not active');
    END IF;
    
    v_new_balance := v_current_balance + p_amount;
    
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
        p_transaction_id, v_transaction_number, v_account_id, 'DEPOSIT',
        p_amount, v_current_balance, v_new_balance, 
        NVL(p_description, 'Cash deposit'), p_processed_by, p_branch_id
    );
    
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Account not found');
END;
/

CREATE OR REPLACE PROCEDURE withdraw_money(
    p_account_number IN VARCHAR2,
    p_amount IN NUMBER,
    p_description IN VARCHAR2 DEFAULT NULL,
    p_processed_by IN NUMBER,
    p_branch_id IN NUMBER,
    p_transaction_id OUT NUMBER
) AS
    v_account_id NUMBER(10);
    v_current_balance NUMBER(15,2);
    v_new_balance NUMBER(15,2);
    v_transaction_number VARCHAR2(20);
    v_account_status VARCHAR2(10);
    v_min_balance NUMBER(10,2);
    v_account_type_id NUMBER(2);
BEGIN
    IF p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Withdrawal amount must be positive');
    END IF;
    
    SELECT a.account_id, a.balance, a.status, a.account_type_id, at.min_balance
    INTO v_account_id, v_current_balance, v_account_status, v_account_type_id, v_min_balance
    FROM accounts a
    JOIN account_types at ON a.account_type_id = at.type_id
    WHERE a.account_number = p_account_number;
    
    IF v_account_status != 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20006, 'Account is not active');
    END IF;
    
    v_new_balance := v_current_balance - p_amount;
    
    IF v_new_balance < v_min_balance THEN
        RAISE_APPLICATION_ERROR(-20007, 'Insufficient funds. Minimum balance required: ' || v_min_balance);
    END IF;
    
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
        p_transaction_id, v_transaction_number, v_account_id, 'WITHDRAWAL',
        p_amount, v_current_balance, v_new_balance, 
        NVL(p_description, 'Cash withdrawal'), p_processed_by, p_branch_id
    );
    
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20008, 'Account not found');
END;
/

CREATE OR REPLACE PROCEDURE transfer_money(
    p_from_account_number IN VARCHAR2,
    p_to_account_number IN VARCHAR2,
    p_amount IN NUMBER,
    p_description IN VARCHAR2 DEFAULT NULL,
    p_processed_by IN NUMBER,
    p_branch_id IN NUMBER,
    p_from_transaction_id OUT NUMBER,
    p_to_transaction_id OUT NUMBER
) AS
    v_from_account_id NUMBER(10);
    v_to_account_id NUMBER(10);
    v_from_balance NUMBER(15,2);
    v_to_balance NUMBER(15,2);
    v_from_new_balance NUMBER(15,2);
    v_to_new_balance NUMBER(15,2);
    v_from_status VARCHAR2(10);
    v_to_status VARCHAR2(10);
    v_min_balance NUMBER(10,2);
    v_from_txn_number VARCHAR2(20);
    v_to_txn_number VARCHAR2(20);
BEGIN
    IF p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20009, 'Transfer amount must be positive');
    END IF;
    
    IF p_from_account_number = p_to_account_number THEN
        RAISE_APPLICATION_ERROR(-20010, 'Cannot transfer to the same account');
    END IF;
    
    SELECT a.account_id, a.balance, a.status, at.min_balance
    INTO v_from_account_id, v_from_balance, v_from_status, v_min_balance
    FROM accounts a
    JOIN account_types at ON a.account_type_id = at.type_id
    WHERE a.account_number = p_from_account_number;
    
    SELECT account_id, balance, status
    INTO v_to_account_id, v_to_balance, v_to_status
    FROM accounts 
    WHERE account_number = p_to_account_number;
    
    IF v_from_status != 'ACTIVE' OR v_to_status != 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20011, 'Both accounts must be active');
    END IF;
    
    v_from_new_balance := v_from_balance - p_amount;
    v_to_new_balance := v_to_balance + p_amount;
    
    IF v_from_new_balance < v_min_balance THEN
        RAISE_APPLICATION_ERROR(-20012, 'Insufficient funds in source account');
    END IF;
    
    SELECT transaction_seq.NEXTVAL INTO p_from_transaction_id FROM dual;
    SELECT transaction_seq.NEXTVAL INTO p_to_transaction_id FROM dual;
    
    v_from_txn_number := 'TXN' || LPAD(p_from_transaction_id, 10, '0');
    v_to_txn_number := 'TXN' || LPAD(p_to_transaction_id, 10, '0');
    
    UPDATE accounts 
    SET balance = v_from_new_balance, 
        available_balance = v_from_new_balance,
        updated_date = SYSDATE
    WHERE account_id = v_from_account_id;
    
    UPDATE accounts 
    SET balance = v_to_new_balance, 
        available_balance = v_to_new_balance,
        updated_date = SYSDATE
    WHERE account_id = v_to_account_id;
    
    INSERT INTO transactions (
        transaction_id, transaction_number, account_id, transaction_type,
        amount, balance_before, balance_after, description, 
        reference_account_id, reference_transaction_id, processed_by, branch_id
    ) VALUES (
        p_from_transaction_id, v_from_txn_number, v_from_account_id, 'TRANSFER_OUT',
        p_amount, v_from_balance, v_from_new_balance, 
        NVL(p_description, 'Transfer to ' || p_to_account_number),
        v_to_account_id, p_to_transaction_id, p_processed_by, p_branch_id
    );
    
    INSERT INTO transactions (
        transaction_id, transaction_number, account_id, transaction_type,
        amount, balance_before, balance_after, description, 
        reference_account_id, reference_transaction_id, processed_by, branch_id
    ) VALUES (
        p_to_transaction_id, v_to_txn_number, v_to_account_id, 'TRANSFER_IN',
        p_amount, v_to_balance, v_to_new_balance, 
        NVL(p_description, 'Transfer from ' || p_from_account_number),
        v_from_account_id, p_from_transaction_id, p_processed_by, p_branch_id
    );
    
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20013, 'One or both accounts not found');
END;
/
