
USE ATM_MANAGEMENT_SYSTEM;
GO

CREATE PROCEDURE sp_DeleteAccount
    @AccountID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Check whether account exists
        IF NOT EXISTS (
            SELECT 1
            FROM Accounts WITH (UPDLOCK, HOLDLOCK)
            WHERE AccountID = @AccountID
        )
        BEGIN
            THROW 50081, 'Account does not exist.', 1;
        END;

        -- Check for ATM cards
        IF EXISTS (
            SELECT 1
            FROM ATM_Cards
            WHERE AccountID = @AccountID
        )
        BEGIN
            THROW 50082, 'Cannot delete account because ATM cards are linked to it.', 1;
        END;

        -- Check for transaction history
        IF EXISTS (
            SELECT 1
            FROM Transactions
            WHERE AccountID = @AccountID
        )
        BEGIN
            THROW 50083, 'Cannot delete account because transaction records exist.', 1;
        END;

        -- Check transfers where account is sender or receiver
        IF EXISTS (
            SELECT 1
            FROM Transfers
            WHERE FromAccountID = @AccountID
               OR ToAccountID = @AccountID
        )
        BEGIN
            THROW 50084, 'Cannot delete account because transfer records exist.', 1;
        END;

        -- Delete account
        DELETE FROM Accounts
        WHERE AccountID = @AccountID;

        COMMIT TRANSACTION;

        PRINT 'Account deleted successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO





