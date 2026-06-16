-- ============================================================
-- Lost Update -- FIX (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- SELECT ... FOR UPDATE locks the row, forcing the second session to
-- wait and then re-read the committed value. No update is lost.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice' FOR UPDATE;
-- -> 10000.00  (row now locked)
SELECT pg_sleep(3);
UPDATE accounts SET balance = balance + 500 WHERE owner = 'Alice';   -- 10500
COMMIT;   -- releases the row lock
