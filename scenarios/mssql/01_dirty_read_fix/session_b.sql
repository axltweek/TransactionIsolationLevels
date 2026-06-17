-- ============================================================
-- Dirty Read -- FIX (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

BEGIN TRANSACTION;
    UPDATE accounts SET balance = balance - 8000 WHERE owner = 'Alice';
    -- Holds an exclusive lock; Session A is blocked this entire time.
    WAITFOR DELAY '00:00:10';
ROLLBACK;
-- Session A now unblocks and reads the committed 10000.00.
