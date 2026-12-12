# ATM Management System

## Project Overview

The ATM Management System is a SQL Server database project for managing:

- Customers and their bank accounts
- ATM cards
- ATM machines and available cash
- Deposits and withdrawals
- Transaction history
- Account transfers represented in the database

The implementation uses Microsoft SQL Server, T-SQL, primary and foreign keys, unique constraints, stored procedures, transactions, views, and sample data.

## Technologies

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- T-SQL

## Database

**Database name:** `ATM_MANAGEMENT_SYSTEM`

## Database Tables

| Table | Purpose |
|---|---|
| `Customers` | Stores customer name, phone, email, and creation date |
| `Accounts` | Stores customer accounts, account type, balance, status, and creation date |
| `ATM_Cards` | Stores card numbers, four-digit PINs, expiry dates, status, and failed PIN attempts |
| `ATM_Machines` | Stores ATM codes, locations, available cash, and status |
| `Transactions` | Stores deposits and withdrawals linked to accounts and, when applicable, ATM machines |
| `Transfers` | Stores sender account, receiver account, amount, and related transaction information |

### Table Relationships

- One customer can have multiple accounts.
- One account can have one or more ATM cards.
- One account can have many transactions.
- One ATM can have many transactions.
- A transfer links a sender account, a receiver account, and optionally a transaction.

## Constraints

The scripts implement:

- Primary keys
- Foreign keys
- Unique account numbers
- Unique ATM card numbers
- Unique ATM machine codes
- `NOT NULL`, `DEFAULT`, and data type constraints
- Stored-procedure-level validation for amounts, statuses, duplicate values, dates, and account conditions

There is currently no separate SQL script for T-SQL `CHECK` constraints. Validation is performed by the stored procedures and table defaults.

## Stored Procedures

| Procedure | Purpose |
|---|---|
| `sp_Deposit` | Adds funds to an active account and creates a successful transaction |
| `sp_Withdraw` | Validates account and ATM status, account balance, and ATM cash before completing a withdrawal |
| `sp_Statement` | Displays transaction history, with optional start and end dates |
| `sp_RegisterCustomer` | Creates a customer and validates the customer name and optional phone number |
| `sp_CreateAccount` | Creates an account with a generated account ID and validates account details |
| `sp_CreateATMCard` | Creates an active ATM card with a generated card ID and validates the PIN and expiry date |
| `sp_CheckBalance` | Returns the balance and account details for an active account |
| `sp_DeleteAccount` | Deletes an account only when no linked cards, transactions, or transfers exist |

The deposit and withdrawal procedures use SQL Server transactions and locks to prevent partial updates.

## Views

| View | Purpose |
|---|---|
| `vw_CustomerAccounts` | Joins customer details with account details |
| `vw_TransactionHistory` | Joins transactions with account and customer information |

## Project Structure

```text
ATM_Management_System/
├── 01_CREATE_DATABASE.sql
├── 02_CREATE_TABLES.sql
├── 03_UNIQUE_CONSTRAINTS.sql
├── 04_FOREIGNKEY_CONSTRAINTS.sql
├── 05_INSERT_DATA_INTO_TABLES.sql
├── 06_CREATE_STORED_PROCEDURES.sql
├── 06_WITHDRAW_DEPOSIT_SP.sql
├── 07_BANK_SATEMENT_SP.sql
├── 08_REGISTER_CUSTOMER_SP.sql
├── 09_NEW_ACCOUNT_SP.sql
├── 10_NEW_ATMCARD_SP.sql
├── 11_CHECK_BALANCE_SP.sql
├── 12_DELETE_ACCOUNT_SP.sql
├── 12_VIEWS.sql
├── ATM_Management_System.slnx
├── README.MD
└── .vs/
```

`06_CREATE_STORED_PROCEDURES.sql` and `06_WITHDRAW_DEPOSIT_SP.sql` contain the same deposit and withdrawal procedures. Execute only one of these two files to avoid attempting to create `sp_Deposit` and `sp_Withdraw` twice.

The `.vs/` directory is Visual Studio workspace metadata and is not required to run the database project.

## Setup Instructions

1. Install and start Microsoft SQL Server.
2. Open SQL Server Management Studio.
3. Connect to the SQL Server instance.
4. Open `01_CREATE_DATABASE.sql`.
5. Execute the scripts in the numbered order below.

```text
01_CREATE_DATABASE.sql
02_CREATE_TABLES.sql
03_UNIQUE_CONSTRAINTS.sql
04_FOREIGNKEY_CONSTRAINTS.sql
05_INSERT_DATA_INTO_TABLES.sql
06_CREATE_STORED_PROCEDURES.sql
07_BANK_SATEMENT_SP.sql
08_REGISTER_CUSTOMER_SP.sql
09_NEW_ACCOUNT_SP.sql
10_NEW_ATMCARD_SP.sql
11_CHECK_BALANCE_SP.sql
12_DELETE_ACCOUNT_SP.sql
12_VIEWS.sql
```

Do not execute `06_WITHDRAW_DEPOSIT_SP.sql` when using `06_CREATE_STORED_PROCEDURES.sql`, because it defines the same procedures.

The scripts contain `CREATE DATABASE`, `CREATE TABLE`, `CREATE PROCEDURE`, and `CREATE VIEW` statements. They are intended for a fresh database. Dropping or recreating the database is required before rerunning the setup scripts on an already initialized database.

## Stored Procedure Examples

Set the current database context before running the examples:

```sql
USE ATM_MANAGEMENT_SYSTEM;
GO
```

### Check Balance

```sql
EXEC sp_CheckBalance @AccountID = 101;
```

### Deposit

```sql
EXEC sp_Deposit
    @AccountID = 101,
    @Amount = 1000.00,
    @ATMID = 1;
```

### Withdraw

```sql
EXEC sp_Withdraw
    @AccountID = 101,
    @Amount = 500.00,
    @ATMID = 1;
```

### View Account Statement

```sql
EXEC sp_Statement
    @AccountID = 101,
    @FromDate = '2026-01-01',
    @ToDate = '2026-12-31';
```

The date parameters are optional. To view all transactions, call:

```sql
EXEC sp_Statement @AccountID = 101;
```

### Register a Customer

```sql
EXEC sp_RegisterCustomer
    @FullName = 'Kiran Kumar',
    @Phone = '9876501111',
    @Email = 'kiran@example.com';
```

The procedure returns the generated `CustomerID`.

### Create an Account

```sql
EXEC sp_CreateAccount
    @CustomerID = 5,
    @AccountNumber = 'ACC200001',
    @AccountType = 'Savings',
    @Balance = 10000.00;
```

`@AccountType` must be `Savings` or `Current`.

### Create an ATM Card

```sql
EXEC sp_CreateATMCard
    @AccountID = 105,
    @CardNumber = 'CARD200001',
    @PIN = '6789',
    @ExpiryDate = '2028-12-31';
```

The procedure validates that the PIN contains four digits and that the expiry date is in the future. It does not return the PIN.

### Delete an Account

```sql
EXEC sp_DeleteAccount @AccountID = 105;
```

The account cannot be deleted while linked ATM cards, transactions, or transfer records exist.

## Sample Data

The sample data script inserts:

- Four customers
- Four accounts with IDs `101` through `104`
- Four ATM cards with IDs `201` through `204`
- Two ATM machines

## Testing Checklist

- Register a customer
- Create an account
- Create an ATM card
- Check an account balance
- Deposit funds
- Withdraw funds
- View a dated or complete account statement
- Test insufficient account balance
- Test insufficient ATM cash
- Test duplicate account numbers
- Test duplicate card numbers
- Test invalid customer, account, or ATM values
- Confirm account deletion is rejected while dependent records exist

## Current Limitations

- This is an academic database project, not a production banking system.
- PINs are stored as plain text in the `PIN CHAR(4)` column.
- There is no card authentication or automatic failed-attempt blocking procedure.
- The `Transfers` table exists, but no stored procedure performs account-to-account transfers.
- No ATM-machine creation or deletion procedure is implemented.
- The scripts do not include a separate test script.
- Production systems would require stronger security, auditing, concurrency controls, encryption, and access management.

## Project Status

Core database implementation is complete: tables, relationships, constraints, sample data, stored procedures, and views are included.
