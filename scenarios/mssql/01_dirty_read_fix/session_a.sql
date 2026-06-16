-- ============================================================
-- Dirty Read -- FIX (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- Default READ COMMITTED never reads uncommitted rows. This SELECT
-- BLOCKS on Session B's exclusive lock until B finishes, then reads
-- only committed data. No dirty read possible.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

USE isolation_demo;
GO

WAITFOR DELAY '00:00:01';   -- let Session B take its write lock first

SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- (Blocks until Session B rolls back ~5s)
-- -> 10000.00  committed value only. No dirty read.
