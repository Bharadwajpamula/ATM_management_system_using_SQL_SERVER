USE ATM_MANAGEMENT_SYSTEM;
GO


--creating foreign keys

ALTER TABLE Accounts
ADD CONSTRAINT FK_Accounts_Customers
FOREIGN KEY (CustomerID)
REFERENCES Customers(CustomerID);
GO

ALTER TABLE ATM_Cards
ADD CONSTRAINT FK_ATM_Cards_Accounts
FOREIGN KEY (AccountID)
REFERENCES Accounts(AccountID);
GO

ALTER TABLE Transactions
ADD CONSTRAINT FK_Transactions_Accounts
FOREIGN KEY (AccountID)
REFERENCES Accounts(AccountID);
GO

ALTER TABLE Transactions
ADD CONSTRAINT FK_Transactions_ATM_Machines
FOREIGN KEY (ATMID)
REFERENCES ATM_Machines(ATMID);
GO

ALTER TABLE Transfers
ADD CONSTRAINT FK_Transfers_FromAccount
FOREIGN KEY (FromAccountID)
REFERENCES Accounts(AccountID);
GO

ALTER TABLE Transfers
ADD CONSTRAINT FK_Transfers_ToAccount
FOREIGN KEY (ToAccountID)
REFERENCES Accounts(AccountID);
GO

ALTER TABLE Transfers
ADD CONSTRAINT FK_Transfers_Transactions
FOREIGN KEY (TransactionID)
REFERENCES Transactions(TransactionID);
GO