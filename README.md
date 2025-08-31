# Banking Management System

A comprehensive banking transaction system built with Oracle Database, Node.js, and Next.js.

## Project Overview

This Banking Management System is designed to serve as a secure, efficient, and scalable solution for modern banking operations. It manages core functionalities such as account creation, transaction processing, loan management, interest calculation, and reporting.

## Technology Stack

- **Database**: Oracle Database
- **Backend**: Node.js with Express.js
- **Frontend**: Next.js with React.js
- **Database Management**: Oracle SQL Developer
- **API Testing**: Postman
- **Version Control**: Git

## Key Features

1. **Account Management**: Create, update, and close bank accounts (Savings, Current, Fixed Deposit)
2. **Transactions**: Secure deposits, withdrawals, and inter-account transfers
3. **Loan Management**: Loan applications, approvals, and repayment tracking
4. **Role-Based Access**: Different privileges for customers, employees, and administrators
5. **Reports & Analytics**: Account statements, monthly summaries, and loan reports
6. **Security**: ACID properties, audit trails, and data integrity

## Project Structure

```
banking-system/
├── database/
│   ├── schema/
│   ├── procedures/
│   ├── functions/
│   ├── triggers/
│   └── sample-data/
├── backend/
│   ├── src/
│   ├── config/
│   └── tests/
├── frontend/
│   ├── components/
│   ├── pages/
│   ├── styles/
│   └── utils/
└── docs/
```

## Team Members

- Nafis Reza Dider (220042168)
- Faiyaz Ahmad Awsaf (220042111)
- Mashrur Faiyaz (220042137)

## Getting Started

### Prerequisites

- Oracle Database 19c or later
- Node.js 18+ and npm
- Oracle SQL Developer

### Installation

1. Clone the repository
2. Set up Oracle Database
3. Run database schema scripts
4. Install backend dependencies
5. Install frontend dependencies
6. Configure environment variables
7. Start the application

## Database Design

The system uses Oracle Database with advanced RDBMS features:
- Complex SQL queries for data retrieval and analytics
- PL/SQL stored procedures, functions, and triggers
- Explicit and implicit cursors for transaction control
- Role-based access and security mechanisms

## License

This project is developed for academic purposes as part of CSE 4410 - Database Management Systems II course.
