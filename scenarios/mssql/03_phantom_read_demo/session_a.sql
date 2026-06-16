-- ============================================================
-- Phantom Read -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- REPEATABLE READ locks rows it has already read, but NOT the range,
-- so new rows matching the predicate can still appear: a phantom.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN TRANSACTION;
    SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
    -- -> 2   (Alice 10000, Carol 7500)
    WAITFOR DELAY '00:00:05';
    SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
    -- -> 3   <-- a new row appeared: PHANTOM read.
COMMIT;
