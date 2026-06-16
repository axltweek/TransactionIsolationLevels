-- ============================================================
-- Lost Update -- DEMO (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- Classic read-modify-write race: both sessions read the same value,
-- compute independently, and write back. One write is silently lost.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN;   -- READ COMMITTED (default)
SELECT balance FROM accounts WHERE owner = 'Alice';
-- -> 10000.00  (read this, then compute "+ 500" in app code)
SELECT pg_sleep(3);
UPDATE accounts SET balance = 10000 + 500 WHERE owner = 'Alice';   -- writes 10500
COMMIT;
