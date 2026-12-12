
USE ATM_MANAGEMENT_SYSTEM;
GO

CREATE PROCEDURE sp_Statement
    @AccountID INT,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Check whether account exists
    IF NOT EXISTS (
        SELECT 1
        FROM Accounts
        WHERE AccountID = @AccountID
    )
    BEGIN
        THROW 50031, 'Account does not exist.', 1;
    END;

    -- Validate date range
    IF @FromDate IS NOT NULL
       AND @ToDate IS NOT NULL
       AND @FromDate > @ToDate
    BEGIN
        THROW 50032, 'From date cannot be later than To date.', 1;
    END;

    -- Display account statement
    SELECT
        TransactionID,
        AccountID,
        ATMID,
        TransactionType,
        Amount,
        TransactionDate,
        TransactionStatus,
        Description
    FROM Transactions
    WHERE AccountID = @AccountID
      AND (@FromDate IS NULL OR TransactionDate >= @FromDate)
      AND (@ToDate IS NULL OR TransactionDate < DATEADD(DAY, 1, @ToDate))
    ORDER BY TransactionDate DESC;
END;
GO




