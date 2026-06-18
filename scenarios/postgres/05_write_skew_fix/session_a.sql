-- ============================================================
-- Write Skew -- FIX (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- SERIALIZABLE (SSI) tracks the read-write dependency between the COUNT read
-- and the cross UPDATE, and aborts one transaction with a serialization failure
-- (40001, "read/write dependencies"). The error fires DURING the UPDATE, so we
-- CATCH it in a PL/pgSQL block -- the realistic "retry on serialization failure"
-- pattern -- which also keeps the connection out of the aborted state that would
-- otherwise make every later query fail with 25P02.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

ROLLBACK;   -- clear any aborted/leftover transaction from a previous run (harmless if none)
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT COUNT(*) FROM on_call WHERE is_active = TRUE;   -- -> 2, invariant holds, "safe" to go off call
SELECT pg_sleep(5);

DO $$
BEGIN
    UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Smith';
EXCEPTION WHEN serialization_failure THEN
    RAISE NOTICE 'Caught 40001 (write skew prevented) -- a real app would RETRY here.';
END $$;

COMMIT;   -- reachable: the error (if this session was the victim) was caught
