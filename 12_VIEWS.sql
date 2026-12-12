
USE ATM_MANAGEMENT_SYSTEM;
GO

CREATE VIEW vw_CustomerAccounts
AS
SELECT
    C.CustomerID,
    C.FullName,
    C.Phone,
    C.Email,
    A.AccountID,
    A.AccountNumber,
    A.AccountType,
    A.Balance,
    A.AccountStatus
FROM Customers C
INNER JOIN Accounts A
    ON C.CustomerID = A.CustomerID;
GO



CREATE VIEW vw_TransactionHistory
AS
SELECT
    T.TransactionID,
    C.CustomerID,
    C.FullName,
    A.AccountID,
    A.AccountNumber,
    T.ATMID,
    T.TransactionType,
    T.Amount,
    T.TransactionDate,
    T.TransactionStatus,
    T.Description
FROM Transactions T
INNER JOIN Accounts A
    ON T.AccountID = A.AccountID
INNER JOIN Customers C
    ON A.CustomerID = C.CustomerID;
GO


