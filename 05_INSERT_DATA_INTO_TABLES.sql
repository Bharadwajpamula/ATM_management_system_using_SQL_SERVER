
USE ATM_MANAGEMENT_SYSTEM;
GO

-- inserting data into customers
INSERT INTO Customers (FullName, Phone, Email)
VALUES
('Rahul', '9876543210', 'rahul@gmail.com'),
('Priya', '9876543211', 'priya@gmail.com'),
('Amit', '9876543212', 'amit@gmail.com'),
('Sneha', '9876543213', 'sneha@gmail.com');
GO

-- inserting data into bank accounts
INSERT INTO Accounts
(AccountID, CustomerID, AccountNumber, AccountType, Balance, AccountStatus)
VALUES
(101, 1, 'ACC000001', 'Savings', 25000.00, 'Active'),
(102, 2, 'ACC000002', 'Current', 40000.00, 'Active'),
(103, 3, 'ACC000003', 'Savings', 15000.00, 'Active'),
(104, 4, 'ACC000004', 'Savings', 30000.00, 'Active');
GO

-- inserting data into ATM cards
INSERT INTO ATM_Cards
(CardID, AccountID, CardNumber, PIN, ExpiryDate, CardStatus, FailedAttempts)
VALUES
(201, 101, 'CARD000001', '1234', '2028-12-31', 'Active', 0),
(202, 102, 'CARD000002', '2345', '2028-12-31', 'Active', 0),
(203, 103, 'CARD000003', '3456', '2028-12-31', 'Active', 0),
(204, 104, 'CARD000004', '4567', '2028-12-31', 'Active', 0);
GO

-- inserting data into atm machines
INSERT INTO ATM_Machines
(ATMCode, Location, CashAvailable, ATMStatus)
VALUES
('ATM001', 'Kukatpally Branch', 500000.00, 'Active'),
('ATM002', 'Miyapur Branch', 300000.00, 'Active');
GO



