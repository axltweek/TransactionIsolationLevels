-- ============================================================
-- Phantom Read -- DEMO (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

WAITFOR DELAY '00:00:01';
BEGIN TRANSACTION;
    INSERT INTO accounts (owner, balance) VALUES ('Dave', 9000.00);
COMMIT;   -- new row commits immediately (no range lock to block it)
WAITFOR DELAY '00:00:05';
DELETE FROM accounts WHERE owner = 'Dave';   -- self-reset
