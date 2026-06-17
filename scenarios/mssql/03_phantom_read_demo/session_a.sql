-- ============================================================
-- Phantom Read -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- REPEATABLE READ locks rows it has already read, but NOT the range,
-- so new rows matching the predicate can still appear: a phantom.
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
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
