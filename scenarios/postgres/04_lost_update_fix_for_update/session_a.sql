-- ============================================================
-- Lost Update -- FIX via FOR UPDATE (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- SELECT ... FOR UPDATE locks the row (pessimistic). The second session waits
-- and then re-reads the committed value. No update is lost, no retry needed.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice' FOR UPDATE;   -- -> 10000.00 (row locked)
SELECT pg_sleep(10);
UPDATE accounts SET balance = balance + 500 WHERE owner = 'Alice';   -- 10500
COMMIT;   -- releases the row lock
