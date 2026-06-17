-- ============================================================
-- Dirty Read -- FIX (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- Default READ COMMITTED never reads uncommitted rows. This SELECT
-- BLOCKS on Session B's exclusive lock until B finishes, then reads
-- only committed data. No dirty read possible.
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

USE isolation_demo;
GO

-- Pin the level explicitly. The connection may still be in READ UNCOMMITTED
-- from the demo (isolation level is session-scoped and sticks), which would
-- silently turn this "fix" back into a dirty read.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

WAITFOR DELAY '00:00:05';   -- let Session B grab its exclusive lock first

SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- Blocks until Session B rolls back, then -> 10000.00 (committed only). No dirty read.
