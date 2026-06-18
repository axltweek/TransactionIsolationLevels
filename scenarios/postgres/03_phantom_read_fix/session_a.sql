-- ============================================================
-- Phantom Read -- FIX (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- PostgreSQL's REPEATABLE READ also prevents phantoms (the SQL standard only
-- requires this at SERIALIZABLE). The new row post-dates the snapshot.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;   -- -> 2
SELECT pg_sleep(5);
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;   -- -> 2 (still)
COMMIT;
