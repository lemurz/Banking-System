INSERT INTO account_types (type_id, type_name, description, min_balance, interest_rate) VALUES
(1, 'SAVINGS', 'Regular savings account with interest', 500.00, 0.0350);

INSERT INTO account_types (type_id, type_name, description, min_balance, interest_rate) VALUES
(2, 'CURRENT', 'Current account for business transactions', 1000.00, 0.0000);

INSERT INTO account_types (type_id, type_name, description, min_balance, interest_rate) VALUES
(3, 'FIXED_DEPOSIT', 'Fixed deposit account with higher interest', 10000.00, 0.0650);

INSERT INTO loan_types (type_id, type_name, description, interest_rate, max_amount, max_term_months) VALUES
(1, 'PERSONAL_LOAN', 'Personal loan for individual needs', 0.1200, 500000.00, 60);

INSERT INTO loan_types (type_id, type_name, description, interest_rate, max_amount, max_term_months) VALUES
(2, 'HOME_LOAN', 'Home loan for property purchase', 0.0850, 5000000.00, 360);

INSERT INTO loan_types (type_id, type_name, description, interest_rate, max_amount, max_term_months) VALUES
(3, 'CAR_LOAN', 'Car loan for vehicle purchase', 0.0950, 1500000.00, 84);

INSERT INTO loan_types (type_id, type_name, description, interest_rate, max_amount, max_term_months) VALUES
(4, 'BUSINESS_LOAN', 'Business loan for commercial purposes', 0.1100, 2000000.00, 120);

INSERT INTO branches (branch_id, branch_code, branch_name, address, city, state, postal_code, phone, email, manager_name) VALUES
(branch_seq.NEXTVAL, 'BR001', 'Main Branch', '123 Banking Street', 'Dhaka', 'Dhaka Division', '1000', '+8801712345678', 'main@bank.com', 'Kamal Uddin');

INSERT INTO branches (branch_id, branch_code, branch_name, address, city, state, postal_code, phone, email, manager_name) VALUES
(branch_seq.NEXTVAL, 'BR002', 'Gulshan Branch', '456 Gulshan Avenue', 'Dhaka', 'Dhaka Division', '1212', '+8801712345679', 'gulshan@bank.com', 'Rashida Begum');

INSERT INTO branches (branch_id, branch_code, branch_name, address, city, state, postal_code, phone, email, manager_name) VALUES
(branch_seq.NEXTVAL, 'BR003', 'Chittagong Branch', '789 Port Road', 'Chittagong', 'Chittagong Division', '4000', '+8801712345680', 'chittagong@bank.com', 'Abdul Rahman');

INSERT INTO employees (employee_id, employee_code, first_name, last_name, email, phone, address, city, state, postal_code, salary, position, department, branch_id) VALUES
(employee_seq.NEXTVAL, 'EMP001', 'Kamal', 'Uddin', 'kamal.uddin@bank.com', '+8801712345678', '123 Manager Street', 'Dhaka', 'Dhaka Division', '1000', 80000.00, 'Branch Manager', 'Management', 3001);

INSERT INTO employees (employee_id, employee_code, first_name, last_name, email, phone, address, city, state, postal_code, salary, position, department, branch_id, manager_id) VALUES
(employee_seq.NEXTVAL, 'EMP002', 'Rashida', 'Begum', 'rashida.begum@bank.com', '+8801712345679', '456 Staff Avenue', 'Dhaka', 'Dhaka Division', '1212', 60000.00, 'Assistant Manager', 'Operations', 3002, 2001);

INSERT INTO employees (employee_id, employee_code, first_name, last_name, email, phone, address, city, state, postal_code, salary, position, department, branch_id, manager_id) VALUES
(employee_seq.NEXTVAL, 'EMP003', 'Abdul', 'Rahman', 'abdul.rahman@bank.com', '+8801712345680', '789 Employee Lane', 'Chittagong', 'Chittagong Division', '4000', 75000.00, 'Branch Manager', 'Management', 3003, 2001);

INSERT INTO employees (employee_id, employee_code, first_name, last_name, email, phone, address, city, state, postal_code, salary, position, department, branch_id, manager_id) VALUES
(employee_seq.NEXTVAL, 'EMP004', 'Fatima', 'Khan', 'fatima.khan@bank.com', '+8801712345681', '321 Teller Street', 'Dhaka', 'Dhaka Division', '1000', 35000.00, 'Teller', 'Customer Service', 3001, 2001);

INSERT INTO employees (employee_id, employee_code, first_name, last_name, email, phone, address, city, state, postal_code, salary, position, department, branch_id, manager_id) VALUES
(employee_seq.NEXTVAL, 'EMP005', 'Mohammad', 'Ali', 'mohammad.ali@bank.com', '+8801712345682', '654 Loan Officer Road', 'Dhaka', 'Dhaka Division', '1212', 45000.00, 'Loan Officer', 'Lending', 3002, 2002);

INSERT INTO customers (customer_id, customer_code, first_name, last_name, date_of_birth, gender, email, phone, address, city, state, postal_code, national_id, occupation, annual_income, branch_id, created_by) VALUES
(customer_seq.NEXTVAL, 'CUST001', 'Ahmed', 'Hassan', DATE '1985-03-15', 'M', 'ahmed.hassan@email.com', '+8801812345678', '123 Customer Street', 'Dhaka', 'Dhaka Division', '1000', '1234567890123', 'Software Engineer', 600000.00, 3001, 2001);

INSERT INTO customers (customer_id, customer_code, first_name, last_name, date_of_birth, gender, email, phone, address, city, state, postal_code, national_id, occupation, annual_income, branch_id, created_by) VALUES
(customer_seq.NEXTVAL, 'CUST002', 'Fatima', 'Rahman', DATE '1990-07-22', 'F', 'fatima.rahman@email.com', '+8801812345679', '456 Client Avenue', 'Dhaka', 'Dhaka Division', '1212', '2345678901234', 'Doctor', 800000.00, 3002, 2002);

INSERT INTO customers (customer_id, customer_code, first_name, last_name, date_of_birth, gender, email, phone, address, city, state, postal_code, national_id, occupation, annual_income, branch_id, created_by) VALUES
(customer_seq.NEXTVAL, 'CUST003', 'Mohammad', 'Islam', DATE '1982-11-08', 'M', 'mohammad.islam@email.com', '+8801812345680', '789 Business Road', 'Chittagong', 'Chittagong Division', '4000', '3456789012345', 'Business Owner', 1200000.00, 3003, 2003);

INSERT INTO accounts (account_id, account_number, customer_id, account_type_id, branch_id, balance, available_balance, interest_rate, created_by) VALUES
(account_seq.NEXTVAL, 'ACC001000000001', 1001, 1, 3001, 25000.00, 25000.00, 0.0350, 2001);

INSERT INTO accounts (account_id, account_number, customer_id, account_type_id, branch_id, balance, available_balance, interest_rate, created_by) VALUES
(account_seq.NEXTVAL, 'ACC001000000002', 1001, 2, 3001, 50000.00, 50000.00, 0.0000, 2001);

INSERT INTO accounts (account_id, account_number, customer_id, account_type_id, branch_id, balance, available_balance, interest_rate, created_by) VALUES
(account_seq.NEXTVAL, 'ACC002000000001', 1002, 1, 3002, 75000.00, 75000.00, 0.0350, 2002);

INSERT INTO accounts (account_id, account_number, customer_id, account_type_id, branch_id, balance, available_balance, interest_rate, created_by) VALUES
(account_seq.NEXTVAL, 'ACC003000000001', 1003, 2, 3003, 150000.00, 150000.00, 0.0000, 2003);

INSERT INTO accounts (account_id, account_number, customer_id, account_type_id, branch_id, balance, available_balance, interest_rate, created_by) VALUES
(account_seq.NEXTVAL, 'ACC003000000002', 1003, 3, 3003, 500000.00, 500000.00, 0.0650, 2003);

COMMIT;
