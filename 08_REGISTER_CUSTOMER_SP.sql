
USE ATM_MANAGEMENT_SYSTEM;
GO

CREATE PROCEDURE sp_RegisterCustomer
    @FullName VARCHAR(60),
    @Phone CHAR(10) = NULL,
    @Email VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate customer name
    IF @FullName IS NULL OR LTRIM(RTRIM(@FullName)) = ''
    BEGIN
        THROW 50041, 'Customer name is required.', 1;
    END;

    -- Validate phone number if supplied
    IF @Phone IS NOT NULL
       AND (
           LEN(LTRIM(RTRIM(@Phone))) <> 10
           OR LTRIM(RTRIM(@Phone)) LIKE '%[^0-9]%'
       )
    BEGIN
        THROW 50042, 'Phone number must contain exactly 10 digits.', 1;
    END;

    -- Insert customer
    INSERT INTO Customers (FullName, Phone, Email)
    VALUES (
        LTRIM(RTRIM(@FullName)),
        @Phone,
        @Email
    );

    -- Return newly created customer
    SELECT
        CustomerID,
        FullName,
        Phone,
        Email,
        CreatedAt
    FROM Customers
    WHERE CustomerID = SCOPE_IDENTITY();
END;
GO


