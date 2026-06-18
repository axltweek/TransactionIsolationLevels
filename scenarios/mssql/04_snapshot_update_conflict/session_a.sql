-- ============================================================
-- Snapshot Update Conflict (SQL Server)   |   Session A = first writer
-- ============================================================
-- Two SNAPSHOT transactions update the SAME row. The first to commit
-- wins; the second is aborted with an update-conflict error.
-- (Watch the ERROR appear in Session B.)
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

USE isolation_demo;
GO
ALTER DATABASE isolation_demo SET ALLOW_SNAPSHOT_ISOLATION ON;
GO

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN TRANSACTION;
    UPDATE accounts SET balance = balance + 500 WHERE owner = 'Bob';  -- 5000 -> 5500
    WAITFOR DELAY '00:00:05';   -- hold; Session B will try to update the same row
COMMIT;   -- Session A wins
WAITFOR DELAY '00:00:02';
UPDATE accounts SET balance = 5000.00 WHERE owner = 'Bob';   -- self-reset
