-- ============================================================
-- Dirty Read -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- SQL Server CAN expose uncommitted rows via WITH (NOLOCK) /
-- READ UNCOMMITTED. This session reads Alice's balance while
-- Session B's UPDATE is still uncommitted (and about to roll back).
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

USE isolation_demo;
GO

WAITFOR DELAY '00:00:03';   -- give Session B time to start its uncommitted UPDATE

SELECT owner, balance FROM accounts WITH (NOLOCK) WHERE owner = 'Alice';
-- -> 2000.00  <-- Session B's UNCOMMITTED value. It gets rolled back and
--                never truly existed. That is a dirty read.
