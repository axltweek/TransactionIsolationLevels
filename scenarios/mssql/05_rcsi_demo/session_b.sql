-- ============================================================
-- RCSI -- DEMO (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

BEGIN TRANSACTION;
    UPDATE accounts SET balance = balance + 1000 WHERE owner = 'Carol';  -- uncommitted 7500 -> 8500
    -- Holds an exclusive lock. Under RCSI, Session A still is NOT blocked.
    WAITFOR DELAY '00:00:05';
COMMIT;
WAITFOR DELAY '00:00:01';
UPDATE accounts SET balance = 7500.00 WHERE owner = 'Carol';   -- self-reset
