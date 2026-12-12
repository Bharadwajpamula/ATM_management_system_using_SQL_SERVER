
USE ATM_MANAGEMENT_SYSTEM;
GO

CREATE PROCEDURE sp_CheckBalance
    @AccountID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check whether account exists and is active
    IF NOT EXISTS (
        SELECT 1
        FROM Accounts
        WHERE AccountID = @AccountID
          AND AccountStatus = 'Active'
    )
    BEGIN
        THROW 50071, 'Account does not exist or is not active.', 1;
    END;

    -- Display account balance
    SELECT
        AccountID,
        AccountNumber,
        AccountType,
        Balance,
        AccountStatus
    FROM Accounts
    WHERE AccountID = @AccountID;
END;
GO





