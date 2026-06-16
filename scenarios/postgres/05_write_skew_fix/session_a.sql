-- ============================================================
-- Write Skew -- FIX (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- SERIALIZABLE (SSI) tracks read-write dependencies and aborts one of
-- the two transactions when they would together break serializability.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT COUNT(*) FROM on_call WHERE shift_date = CURRENT_DATE AND is_active = TRUE;
-- -> 2
SELECT pg_sleep(3);
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Smith' AND shift_date = CURRENT_DATE;
COMMIT;
