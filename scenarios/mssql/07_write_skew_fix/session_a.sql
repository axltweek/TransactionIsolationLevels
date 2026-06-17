-- ============================================================
-- Write Skew -- FIX (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- SERIALIZABLE takes key-range locks over the predicate and holds them to
-- commit. Each session's UPDATE then needs a row the OTHER's range lock
-- covers, so they deadlock; SQL Server kills one (Msg 1205) and the invariant
-- survives. (PostgreSQL reaches the same result via an SSI abort, error 40001.)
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
    SELECT COUNT(*) FROM on_call WHERE is_active = 1;   -- -> 2 (holds a key-range lock over the predicate)
    WAITFOR DELAY '00:00:05';
    UPDATE on_call SET is_active = 0 WHERE doctor_name = 'Dr. Smith';
COMMIT;
-- This session may instead be chosen as the deadlock victim (Msg 1205).

-- Restore state. Whichever session SURVIVES the deadlock runs this; the
-- victim's batch aborts before here, so having the reset in both sessions
-- guarantees the table is restored regardless of which one was killed.
UPDATE on_call SET is_active = 1;
