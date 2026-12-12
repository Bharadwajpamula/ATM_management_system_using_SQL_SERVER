
USE ATM_MANAGEMENT_SYSTEM;
GO


--DEPOSIT

CREATE PROCEDURE sp_Deposit
    @AccountID INT,
    @Amount DECIMAL(18,2),
    @ATMID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Amount <= 0
    BEGIN
        THROW 50001, 'Deposit amount must be greater than zero.', 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Check whether the account exists and is active
        IF NOT EXISTS (
            SELECT 1
            FROM Accounts WITH (UPDLOCK, HOLDLOCK)
            WHERE AccountID = @AccountID
              AND AccountStatus = 'Active'
        )
        BEGIN
            THROW 50002, 'Account does not exist or is not active.', 1;
        END;

        -- Check ATM if an ATMID was supplied
        IF @ATMID IS NOT NULL
           AND NOT EXISTS (
               SELECT 1
               FROM ATM_Machines
               WHERE ATMID = @ATMID
                 AND ATMStatus = 'Active'
           )
        BEGIN
            THROW 50003, 'ATM does not exist or is not active.', 1;
        END;

        -- Update account balance
        UPDATE Accounts
        SET Balance = Balance + @Amount
        WHERE AccountID = @AccountID;

        -- Record the deposit
        INSERT INTO Transactions
        (AccountID, ATMID, TransactionType, Amount,
         TransactionStatus, Description)
        VALUES
        (@AccountID, @ATMID, 'Deposit', @Amount,
         'Success', 'Cash deposit');

        COMMIT TRANSACTION;

        PRINT 'Deposit completed successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO





--WITHDRAW

CREATE PROCEDURE sp_Withdraw
    @AccountID INT,
    @Amount DECIMAL(18,2),
    @ATMID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Amount <= 0
    BEGIN
        THROW 50011, 'Withdrawal amount must be greater than zero.', 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Lock and check the account
        IF NOT EXISTS (
            SELECT 1
            FROM Accounts WITH (UPDLOCK, HOLDLOCK)
            WHERE AccountID = @AccountID
              AND AccountStatus = 'Active'
        )
        BEGIN
            THROW 50012, 'Account does not exist or is not active.', 1;
        END;

        -- Lock and check the ATM
        IF NOT EXISTS (
            SELECT 1
            FROM ATM_Machines WITH (UPDLOCK, HOLDLOCK)
            WHERE ATMID = @ATMID
              AND ATMStatus = 'Active'
        )
        BEGIN
            THROW 50013, 'ATM does not exist or is not active.', 1;
        END;

        -- Check account balance
        IF (
            SELECT Balance
            FROM Accounts
            WHERE AccountID = @AccountID
        ) < @Amount
        BEGIN
            THROW 50014, 'Insufficient account balance.', 1;
        END;

        -- Check ATM cash
        IF (
            SELECT CashAvailable
            FROM ATM_Machines
            WHERE ATMID = @ATMID
        ) < @Amount
        BEGIN
            THROW 50015, 'ATM does not have sufficient cash.', 1;
        END;

        -- Deduct amount from account
        UPDATE Accounts
        SET Balance = Balance - @Amount
        WHERE AccountID = @AccountID;

        -- Deduct amount from ATM
        UPDATE ATM_Machines
        SET CashAvailable = CashAvailable - @Amount
        WHERE ATMID = @ATMID;

        -- Record withdrawal
        INSERT INTO Transactions
        (
            AccountID,
            ATMID,
            TransactionType,
            Amount,
            TransactionStatus,
            Description
        )
        VALUES
        (
            @AccountID,
            @ATMID,
            'Withdrawal',
            @Amount,
            'Success',
            'ATM cash withdrawal'
        );

        COMMIT TRANSACTION;

        PRINT 'Withdrawal completed successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO
