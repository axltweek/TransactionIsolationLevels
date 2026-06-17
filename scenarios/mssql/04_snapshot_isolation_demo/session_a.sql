-- ============================================================
-- Snapshot Isolation -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- SNAPSHOT gives the transaction a consistent view as of its start.
-- No shared locks; writers do not block readers. Session B's committed
-- change stays invisible until this transaction ends.
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

USE isolation_demo;
GO
-- One-time setup (safe to re-run; does NOT drop connections):
ALTER DATABASE isolation_demo SET ALLOW_SNAPSHOT_ISOLATION ON;
GO

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN TRANSACTION;
    SELECT owner, balance FROM accounts WHERE owner = 'Alice';
    -- -> 10000.00  (snapshot taken at transaction start)
    WAITFOR DELAY '00:00:05';
    SELECT owner, balance FROM accounts WHERE owner = 'Alice';
    -- -> 10000.00  STILL -- Session B's committed update is invisible here.
COMMIT;

SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 7000.00  now visible: the snapshot has ended.
