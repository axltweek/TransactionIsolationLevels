-- ============================================================
-- Phantom Read -- FIX (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- SERIALIZABLE escalates to RANGE locks: it locks the whole predicate
-- range (balance > 7000), so no row can be inserted into it.
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN TRANSACTION;
    SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
    -- -> 2
    WAITFOR DELAY '00:00:10';
    SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
    -- -> 2   <-- unchanged: phantom prevented by the range lock.
COMMIT;   -- range lock released; Session B's INSERT now proceeds
