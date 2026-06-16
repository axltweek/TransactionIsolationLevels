-- ============================================================
-- Phantom Read -- DEMO (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- At READ COMMITTED a re-run range query can pick up rows another
-- transaction inserted and committed in between: a phantom.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- -> 2   (Alice 10000, Carol 7500)
SELECT pg_sleep(5);
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- -> 3   <-- a new row appeared: phantom read.
COMMIT;
