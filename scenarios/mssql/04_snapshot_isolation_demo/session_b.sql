-- ============================================================
-- Snapshot Isolation -- DEMO (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

BEGIN TRANSACTION;
    UPDATE accounts SET balance = balance - 3000 WHERE owner = 'Alice';  -- 10000 -> 7000
COMMIT;   -- succeeds immediately; the SNAPSHOT reader never blocked it
WAITFOR DELAY '00:00:10';
UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';   -- self-reset
