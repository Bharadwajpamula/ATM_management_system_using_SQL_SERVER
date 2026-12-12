USE ATM_MANAGEMENT_SYSTEM;
GO



-- adding uniq constraints

ALTER TABLE Accounts
ADD CONSTRAINT Unq_AccountNumber
UNIQUE (AccountNumber);
GO

ALTER TABLE ATM_Cards
ADD CONSTRAINT Unq_ATM_CardNumber
UNIQUE (CardNumber);
GO

ALTER TABLE ATM_Machines
ADD CONSTRAINT Unq_Atm_Machines_Code
UNIQUE (ATMCode);
GO