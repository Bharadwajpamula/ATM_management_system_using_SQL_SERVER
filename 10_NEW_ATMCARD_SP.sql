
USE ATM_MANAGEMENT_SYSTEM;
GO

CREATE PROCEDURE sp_CreateATMCard
    @AccountID INT,
    @CardNumber VARCHAR(20),
    @PIN CHAR(4),
    @ExpiryDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Check whether account exists and is active
        IF NOT EXISTS (
            SELECT 1
            FROM Accounts
            WHERE AccountID = @AccountID
              AND AccountStatus = 'Active'
        )
        BEGIN
            THROW 50061, 'Account does not exist or is not active.', 1;
        END;

        -- Validate card number
        IF @CardNumber IS NULL
           OR LTRIM(RTRIM(@CardNumber)) = ''
        BEGIN
            THROW 50062, 'Card number is required.', 1;
        END;

        -- Validate PIN
        IF @PIN IS NULL OR @PIN LIKE '%[^0-9]%'
        BEGIN
            THROW 50063, 'PIN must contain exactly four digits.', 1;
        END;

        -- Validate expiry date
        IF @ExpiryDate IS NULL OR @ExpiryDate <= CAST(GETDATE() AS DATE)
        BEGIN
            THROW 50064, 'Card expiry date must be in the future.', 1;
        END;

        -- Check duplicate card number
        IF EXISTS (
            SELECT 1
            FROM ATM_Cards
            WHERE CardNumber = @CardNumber
        )
        BEGIN
            THROW 50065, 'Card number already exists.', 1;
        END;

        -- Generate next CardID
        DECLARE @NewCardID INT;

        SELECT @NewCardID = ISNULL(MAX(CardID), 0) + 1
        FROM ATM_Cards WITH (UPDLOCK, HOLDLOCK);

        -- Insert ATM card
        INSERT INTO ATM_Cards
        (
            CardID,
            AccountID,
            CardNumber,
            PIN,
            ExpiryDate,
            CardStatus,
            FailedAttempts
        )
        VALUES
        (
            @NewCardID,
            @AccountID,
            @CardNumber,
            @PIN,
            @ExpiryDate,
            'Active',
            0
        );

        COMMIT TRANSACTION;

        -- Return new card details (do not return PIN)
        SELECT
            CardID,
            AccountID,
            CardNumber,
            ExpiryDate,
            CardStatus,
            FailedAttempts
        FROM ATM_Cards
        WHERE CardID = @NewCardID;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO


