
USE ATM_MANAGEMENT_SYSTEM;
GO

CREATE PROCEDURE sp_CreateAccount
    @CustomerID INT,
    @AccountNumber VARCHAR(20),
    @AccountType VARCHAR(20),
    @Balance DECIMAL(18,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Check customer
        IF NOT EXISTS (
            SELECT 1
            FROM Customers
            WHERE CustomerID = @CustomerID
        )
        BEGIN
            THROW 50051, 'Customer does not exist.', 1;
        END;

        -- Validate account number
        IF @AccountNumber IS NULL
           OR LTRIM(RTRIM(@AccountNumber)) = ''
        BEGIN
            THROW 50052, 'Account number is required.', 1;
        END;

        -- Validate account type
        IF @AccountType NOT IN ('Savings', 'Current')
        BEGIN
            THROW 50053, 'Account type must be Savings or Current.', 1;
        END;

        -- Validate opening balance
        IF @Balance < 0
        BEGIN
            THROW 50054, 'Opening balance cannot be negative.', 1;
        END;

        -- Check duplicate account number
        IF EXISTS (
            SELECT 1
            FROM Accounts
            WHERE AccountNumber = @AccountNumber
        )
        BEGIN
            THROW 50055, 'Account number already exists.', 1;
        END;

        -- Generate next AccountID safely
        DECLARE @NewAccountID INT;

        SELECT @NewAccountID = ISNULL(MAX(AccountID), 0) + 1
        FROM Accounts WITH (UPDLOCK, HOLDLOCK);

        -- Create account
        INSERT INTO Accounts
        (
            AccountID,
            CustomerID,
            AccountNumber,
            AccountType,
            Balance,
            AccountStatus
        )
        VALUES
        (
            @NewAccountID,
            @CustomerID,
            @AccountNumber,
            @AccountType,
            @Balance,
            'Active'
        );

        COMMIT TRANSACTION;

        -- Return new account details
        SELECT *
        FROM Accounts
        WHERE AccountID = @NewAccountID;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO



