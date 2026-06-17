-- ============================================================
-- Write Skew -- DEMO (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- Invariant: at least one doctor must stay on call. At READ COMMITTED each
-- session checks the count (sees 2, releases its shared locks), then takes a
-- DIFFERENT doctor off call. The two writes never conflict, so both commit
-- and the invariant breaks.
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
    SELECT COUNT(*) FROM on_call WHERE is_active = 1;   -- -> 2, invariant holds, safe to go off call
    WAITFOR DELAY '00:00:05';
    UPDATE on_call SET is_active = 0 WHERE doctor_name = 'Dr. Smith';
COMMIT;
