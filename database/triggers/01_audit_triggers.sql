CREATE OR REPLACE TRIGGER trg_customers_audit
    AFTER INSERT OR UPDATE OR DELETE ON customers
    FOR EACH ROW
DECLARE
    v_operation VARCHAR2(10);
    v_old_values CLOB;
    v_new_values CLOB;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
        v_new_values := 'customer_id:' || :NEW.customer_id || 
                       ',customer_code:' || :NEW.customer_code ||
                       ',first_name:' || :NEW.first_name ||
                       ',last_name:' || :NEW.last_name ||
                       ',email:' || :NEW.email ||
                       ',phone:' || :NEW.phone ||
                       ',status:' || :NEW.status;
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
        v_old_values := 'customer_id:' || :OLD.customer_id || 
                       ',customer_code:' || :OLD.customer_code ||
                       ',first_name:' || :OLD.first_name ||
                       ',last_name:' || :OLD.last_name ||
                       ',email:' || :OLD.email ||
                       ',phone:' || :OLD.phone ||
                       ',status:' || :OLD.status;
        v_new_values := 'customer_id:' || :NEW.customer_id || 
                       ',customer_code:' || :NEW.customer_code ||
                       ',first_name:' || :NEW.first_name ||
                       ',last_name:' || :NEW.last_name ||
                       ',email:' || :NEW.email ||
                       ',phone:' || :NEW.phone ||
                       ',status:' || :NEW.status;
    ELSIF DELETING THEN
        v_operation := 'DELETE';
        v_old_values := 'customer_id:' || :OLD.customer_id || 
                       ',customer_code:' || :OLD.customer_code ||
                       ',first_name:' || :OLD.first_name ||
                       ',last_name:' || :OLD.last_name ||
                       ',email:' || :OLD.email ||
                       ',phone:' || :OLD.phone ||
                       ',status:' || :OLD.status;
    END IF;
    
    INSERT INTO audit_log (
        audit_id, table_name, operation, record_id, 
        old_values, new_values, changed_by
    ) VALUES (
        audit_seq.NEXTVAL, 'CUSTOMERS', v_operation, 
        COALESCE(:NEW.customer_id, :OLD.customer_id),
        v_old_values, v_new_values, 
        COALESCE(:NEW.created_by, :OLD.created_by)
    );
END;
/

CREATE OR REPLACE TRIGGER trg_accounts_audit
    AFTER INSERT OR UPDATE OR DELETE ON accounts
    FOR EACH ROW
DECLARE
    v_operation VARCHAR2(10);
    v_old_values CLOB;
    v_new_values CLOB;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
        v_new_values := 'account_id:' || :NEW.account_id || 
                       ',account_number:' || :NEW.account_number ||
                       ',customer_id:' || :NEW.customer_id ||
                       ',balance:' || :NEW.balance ||
                       ',status:' || :NEW.status;
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
        v_old_values := 'account_id:' || :OLD.account_id || 
                       ',account_number:' || :OLD.account_number ||
                       ',customer_id:' || :OLD.customer_id ||
                       ',balance:' || :OLD.balance ||
                       ',status:' || :OLD.status;
        v_new_values := 'account_id:' || :NEW.account_id || 
                       ',account_number:' || :NEW.account_number ||
                       ',customer_id:' || :NEW.customer_id ||
                       ',balance:' || :NEW.balance ||
                       ',status:' || :NEW.status;
    ELSIF DELETING THEN
        v_operation := 'DELETE';
        v_old_values := 'account_id:' || :OLD.account_id || 
                       ',account_number:' || :OLD.account_number ||
                       ',customer_id:' || :OLD.customer_id ||
                       ',balance:' || :OLD.balance ||
                       ',status:' || :OLD.status;
    END IF;
    
    INSERT INTO audit_log (
        audit_id, table_name, operation, record_id, 
        old_values, new_values, changed_by
    ) VALUES (
        audit_seq.NEXTVAL, 'ACCOUNTS', v_operation, 
        COALESCE(:NEW.account_id, :OLD.account_id),
        v_old_values, v_new_values, 
        COALESCE(:NEW.created_by, :OLD.created_by)
    );
END;
/

CREATE OR REPLACE TRIGGER trg_transactions_audit
    AFTER INSERT OR UPDATE OR DELETE ON transactions
    FOR EACH ROW
DECLARE
    v_operation VARCHAR2(10);
    v_old_values CLOB;
    v_new_values CLOB;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
        v_new_values := 'transaction_id:' || :NEW.transaction_id || 
                       ',transaction_number:' || :NEW.transaction_number ||
                       ',account_id:' || :NEW.account_id ||
                       ',transaction_type:' || :NEW.transaction_type ||
                       ',amount:' || :NEW.amount ||
                       ',status:' || :NEW.status;
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
        v_old_values := 'transaction_id:' || :OLD.transaction_id || 
                       ',transaction_number:' || :OLD.transaction_number ||
                       ',account_id:' || :OLD.account_id ||
                       ',transaction_type:' || :OLD.transaction_type ||
                       ',amount:' || :OLD.amount ||
                       ',status:' || :OLD.status;
        v_new_values := 'transaction_id:' || :NEW.transaction_id || 
                       ',transaction_number:' || :NEW.transaction_number ||
                       ',account_id:' || :NEW.account_id ||
                       ',transaction_type:' || :NEW.transaction_type ||
                       ',amount:' || :NEW.amount ||
                       ',status:' || :NEW.status;
    ELSIF DELETING THEN
        v_operation := 'DELETE';
        v_old_values := 'transaction_id:' || :OLD.transaction_id || 
                       ',transaction_number:' || :OLD.transaction_number ||
                       ',account_id:' || :OLD.account_id ||
                       ',transaction_type:' || :OLD.transaction_type ||
                       ',amount:' || :OLD.amount ||
                       ',status:' || :OLD.status;
    END IF;
    
    INSERT INTO audit_log (
        audit_id, table_name, operation, record_id, 
        old_values, new_values, changed_by
    ) VALUES (
        audit_seq.NEXTVAL, 'TRANSACTIONS', v_operation, 
        COALESCE(:NEW.transaction_id, :OLD.transaction_id),
        v_old_values, v_new_values, 
        COALESCE(:NEW.processed_by, :OLD.processed_by)
    );
END;
/

CREATE OR REPLACE TRIGGER trg_loans_audit
    AFTER INSERT OR UPDATE OR DELETE ON loans
    FOR EACH ROW
DECLARE
    v_operation VARCHAR2(10);
    v_old_values CLOB;
    v_new_values CLOB;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
        v_new_values := 'loan_id:' || :NEW.loan_id || 
                       ',loan_number:' || :NEW.loan_number ||
                       ',customer_id:' || :NEW.customer_id ||
                       ',principal_amount:' || :NEW.principal_amount ||
                       ',outstanding_balance:' || :NEW.outstanding_balance ||
                       ',status:' || :NEW.status;
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
        v_old_values := 'loan_id:' || :OLD.loan_id || 
                       ',loan_number:' || :OLD.loan_number ||
                       ',customer_id:' || :OLD.customer_id ||
                       ',principal_amount:' || :OLD.principal_amount ||
                       ',outstanding_balance:' || :OLD.outstanding_balance ||
                       ',status:' || :OLD.status;
        v_new_values := 'loan_id:' || :NEW.loan_id || 
                       ',loan_number:' || :NEW.loan_number ||
                       ',customer_id:' || :NEW.customer_id ||
                       ',principal_amount:' || :NEW.principal_amount ||
                       ',outstanding_balance:' || :NEW.outstanding_balance ||
                       ',status:' || :NEW.status;
    ELSIF DELETING THEN
        v_operation := 'DELETE';
        v_old_values := 'loan_id:' || :OLD.loan_id || 
                       ',loan_number:' || :OLD.loan_number ||
                       ',customer_id:' || :OLD.customer_id ||
                       ',principal_amount:' || :OLD.principal_amount ||
                       ',outstanding_balance:' || :OLD.outstanding_balance ||
                       ',status:' || :OLD.status;
    END IF;
    
    INSERT INTO audit_log (
        audit_id, table_name, operation, record_id, 
        old_values, new_values, changed_by
    ) VALUES (
        audit_seq.NEXTVAL, 'LOANS', v_operation, 
        COALESCE(:NEW.loan_id, :OLD.loan_id),
        v_old_values, v_new_values, 
        COALESCE(:NEW.approved_by, :OLD.approved_by)
    );
END;
/

CREATE OR REPLACE TRIGGER trg_account_balance_check
    BEFORE UPDATE ON accounts
    FOR EACH ROW
DECLARE
    v_min_balance NUMBER(10,2);
BEGIN
    SELECT min_balance INTO v_min_balance
    FROM account_types
    WHERE type_id = :NEW.account_type_id;
    
    IF :NEW.balance < v_min_balance THEN
        RAISE_APPLICATION_ERROR(-20025, 'Account balance cannot be below minimum balance: ' || v_min_balance);
    END IF;
    
    :NEW.updated_date := SYSDATE;
END;
/

CREATE OR REPLACE TRIGGER trg_customer_update_timestamp
    BEFORE UPDATE ON customers
    FOR EACH ROW
BEGIN
    :NEW.updated_date := SYSDATE;
END;
/

CREATE OR REPLACE TRIGGER trg_loan_update_timestamp
    BEFORE UPDATE ON loans
    FOR EACH ROW
BEGIN
    :NEW.updated_date := SYSDATE;
END;
/

CREATE OR REPLACE TRIGGER trg_employee_update_timestamp
    BEFORE UPDATE ON employees
    FOR EACH ROW
BEGIN
    :NEW.updated_date := SYSDATE;
END;
/
