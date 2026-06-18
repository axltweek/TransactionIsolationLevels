-- ============================================================
-- Write Skew -- DEMO (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- Invariant: at least one doctor must stay on call. At REPEATABLE READ each
-- session checks the count (2), then takes a DIFFERENT doctor off call.
-- Neither write conflicts with the other, so both commit and the invariant breaks.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) FROM on_call WHERE is_active = TRUE;   -- -> 2, invariant holds, safe to go off call
SELECT pg_sleep(5);
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Smith';
COMMIT;
