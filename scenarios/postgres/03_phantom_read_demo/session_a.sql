-- ============================================================
-- Phantom Read -- DEMO (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- At READ COMMITTED a re-run range query can pick up rows another
-- transaction inserted and committed in between: a phantom.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;   -- -> 2
SELECT pg_sleep(5);
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;   -- -> 3 (phantom)
COMMIT;
