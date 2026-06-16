-- ============================================================
-- Phantom Read -- FIX (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

WAITFOR DELAY '00:00:01';
BEGIN TRANSACTION;
    INSERT INTO accounts (owner, balance) VALUES ('Dave', 9000.00);
    -- (Blocks: SERIALIZABLE holds a range lock over balance > 7000.
    --  Proceeds only after Session A commits.)
COMMIT;
DELETE FROM accounts WHERE owner = 'Dave';   -- self-reset
