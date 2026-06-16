-- ============================================================
-- Snapshot Update Conflict (SQL Server)   |   Session B = second writer
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
WAITFOR DELAY '00:00:01';
BEGIN TRANSACTION;
    UPDATE accounts SET balance = balance + 200 WHERE owner = 'Bob';
    -- (Blocks until Session A commits, then FAILS:)
    --   Msg 3960: Snapshot isolation transaction aborted due to update conflict.
COMMIT;   -- never reached
