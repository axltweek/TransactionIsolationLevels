-- ============================================================
-- Phantom Read -- FIX (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- SERIALIZABLE escalates to RANGE locks: it locks the whole predicate
-- range (balance > 7000), so no row can be inserted into it.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN TRANSACTION;
    SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
    -- -> 2
    WAITFOR DELAY '00:00:05';
    SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
    -- -> 2   <-- unchanged: phantom prevented by the range lock.
COMMIT;   -- range lock released; Session B's INSERT now proceeds
