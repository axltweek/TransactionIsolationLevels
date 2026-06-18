-- ============================================================
-- Lost Update -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- Read-modify-write race. Under READ COMMITTED the shared lock is released
-- right after the read, so both sessions read the same value and both write
-- back -- one update is silently overwritten.
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
    SELECT balance FROM accounts WHERE owner = 'Alice';   -- -> 10000.00 (then compute + 500)
    WAITFOR DELAY '00:00:05';
    -- 10000 = the value the SELECT returned to the app (a bound parameter in real code).
    -- The app computes 10000 + 500 in memory and writes that absolute total back.
    UPDATE accounts SET balance = 10000 + 500 WHERE owner = 'Alice';   -- writes 10500
COMMIT;
