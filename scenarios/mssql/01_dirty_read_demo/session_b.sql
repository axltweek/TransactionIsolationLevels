-- ============================================================
-- Dirty Read -- DEMO (SQL Server)   |   Session B = CREATOR
-- ============================================================
-- Makes an uncommitted change, holds it open for Session A to read,
-- then ROLLS BACK -- which is also the reset (nothing is committed).
-- ============================================================

USE isolation_demo;
GO

BEGIN TRANSACTION;
    UPDATE accounts SET balance = balance - 8000 WHERE owner = 'Alice';
    -- Alice's in-flight balance is now 2000.00 -- NOT committed.
    WAITFOR DELAY '00:00:10';   -- hold the dirty value for Session A to read
ROLLBACK;
-- Alice is back to 10000.00. The transfer never happened, yet Session A
-- already saw the uncommitted 2000.00.
