-- ============================================================
-- RCSI -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- PREREQUISITE: run 00_enable_rcsi.sql once first.
-- With RCSI on, a reader is served the last COMMITTED row version and
-- never waits for a writer's uncommitted change.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

USE isolation_demo;
GO

WAITFOR DELAY '00:00:01';   -- let Session B take its exclusive write lock first

SELECT owner, balance FROM accounts WHERE owner = 'Carol';
-- -> 7500.00 returned IMMEDIATELY (last committed version from the store).
--   With RCSI OFF this SELECT would BLOCK until Session B commits.
