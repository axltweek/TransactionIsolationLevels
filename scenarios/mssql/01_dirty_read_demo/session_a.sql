-- ============================================================
-- Dirty Read -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- SQL Server CAN expose uncommitted rows via WITH (NOLOCK) /
-- READ UNCOMMITTED. This session reads Alice's balance while
-- Session B's UPDATE is still uncommitted (and about to roll back).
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

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;   -- session-level dirty reads (replaces WITH (NOLOCK))

WAITFOR DELAY '00:00:05';   -- give Session B time to start its uncommitted UPDATE
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 2000.00  <-- Session B's UNCOMMITTED 