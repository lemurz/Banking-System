# Banking System Setup Guide

This guide will help you set up and run the Banking Management System.

## Prerequisites

- Oracle Database 19c or later
- Node.js 18+ and npm
- Oracle SQL Developer (optional, for database management)

## Database Setup

1. **Create Oracle Database User and Tablespaces**
   ```sql
   -- Connect as SYSTEM user first
   CONN SYSTEM/your_system_password;
   ALTER SESSION SET "_oracle_script"=true;
   
   -- Create two separate tablespaces for different use cases
   -- Main tablespace for banking data (customers, accounts, loans, etc.)
   CREATE TABLESPACE banking_data
   DATAFILE 'banking_data.dbf' SIZE 100M
   EXTENT MANAGEMENT LOCAL AUTOALLOCATE;
   
   -- Separate tablespace for high-volume transaction data
   CREATE TABLESPACE banking_transactions
   DATAFILE 'banking_transactions.dbf' SIZE 50M
   EXTENT MANAGEMENT LOCAL AUTOALLOCATE;
   
   -- Create banking user with default tablespace
   CREATE USER banking_user 
   IDENTIFIED BY banking_password
   DEFAULT TABLESPACE banking_data;
   
   -- Grant necessary privileges
   GRANT CONNECT, RESOURCE TO banking_user;
   GRANT CREATE VIEW, CREATE PROCEDURE, CREATE TRIGGER TO banking_user;
   
   -- Grant quota on both tablespaces
   ALTER USER banking_user QUOTA 500M ON banking_data;
   ALTER USER banking_user QUOTA 200M ON banking_transactions;
   ```

2. **Run Database Scripts**
   ```bash
   # Connect to Oracle as banking_user and run:
   @database/schema/01_create_tables.sql
   @database/schema/02_insert_initial_data.sql
   @database/procedures/01_account_procedures.sql
   @database/procedures/02_loan_procedures.sql
   @database/triggers/01_audit_triggers.sql
   ```

3. **Verify Tablespace Assignment**
   ```sql
   -- Check which tables are in which tablespaces
   SELECT table_name, tablespace_name 
   FROM user_tables 
   ORDER BY tablespace_name, table_name;
   
   -- You should see:
   -- Most tables in BANKING_DATA tablespace
   -- TRANSACTIONS table in BANKING_TRANSACTIONS tablespace
   ```

## Backend Setup

1. **Navigate to backend directory**
   ```bash
   cd backend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment**
   ```bash
   cp .env.example .env
   # Edit .env with your database credentials
   # Update DB_CONNECT_STRING to match your Oracle setup
   # Format: hostname:port/service_name
   # Example: localhost:1521/orcpdb
   ```

4. **Start the server**
   ```bash
   npm run dev
   ```

   The API will be available at `http://localhost:3001`

## Frontend Setup

1. **Navigate to frontend directory**
   ```bash
   cd frontend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Start the development server**
   ```bash
   npm run dev
   ```

   The application will be available at `http://localhost:3000`

## API Endpoints

### Accounts
- `POST /api/accounts/create` - Create new account
- `POST /api/accounts/deposit` - Deposit money
- `POST /api/accounts/withdraw` - Withdraw money
- `POST /api/accounts/transfer` - Transfer money
- `GET /api/accounts/:accountNumber` - Get account details
- `GET /api/accounts/:accountNumber/transactions` - Get account transactions

### Customers
- `POST /api/customers/create` - Create new customer
- `GET /api/customers/:customerId` - Get customer details
- `GET /api/customers` - List customers

### Transactions
- `GET /api/transactions` - List transactions
- `GET /api/transactions/:transactionId` - Get transaction details

### Loans
- `POST /api/loans/apply` - Apply for loan
- `POST /api/loans/:loanId/approve` - Approve loan
- `POST /api/loans/:loanId/disburse` - Disburse loan
- `POST /api/loans/:loanId/payment` - Make loan payment
- `GET /api/loans` - List loans
- `GET /api/loans/:loanId` - Get loan details

### Reports
- `GET /api/reports/dashboard` - Dashboard statistics
- `GET /api/reports/customer-summary` - Customer summary
- `GET /api/reports/branch-performance` - Branch performance
- `GET /api/reports/transaction-summary` - Transaction summary
- `GET /api/reports/loan-portfolio` - Loan portfolio
- `GET /api/reports/account-types` - Account types summary
- `GET /api/reports/monthly-trends` - Monthly trends

## Testing

### Backend Testing
```bash
cd backend
npm test
```

### API Testing with curl
```bash
# Health check
curl http://localhost:3001/api/health

# Get dashboard data
curl http://localhost:3001/api/reports/dashboard
```

## Production Deployment

1. **Build frontend**
   ```bash
   cd frontend
   npm run build
   ```

2. **Start production servers**
   ```bash
   # Backend
   cd backend
   npm start

   # Frontend
   cd frontend
   npm start
   ```

## Troubleshooting

### Database Connection Issues
- Verify Oracle Database is running
- Check connection string in .env file
- Ensure user has proper permissions

### Port Conflicts
- Backend runs on port 3001
- Frontend runs on port 3000
- Change ports in configuration if needed

### Missing Dependencies
```bash
# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install
```

## Security Considerations

- Change default passwords
- Use environment variables for sensitive data
- Implement proper authentication in production
- Enable HTTPS in production
- Regular database backups
- Monitor audit logs

## Performance Optimization

- Use connection pooling (already configured)
- Implement caching for frequently accessed data
- Optimize database queries
- Use indexes appropriately
- Monitor system performance
